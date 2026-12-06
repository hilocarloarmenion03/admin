"use server";
import { redirect } from "next/navigation";
import {isolatedAuth,activate,remembered,forget,clearRemembered} from "@/lib/supabase/remembered";
import { createClient } from "@/lib/supabase/server";
import { isStaffRole, destinationForRole } from "@/lib/auth/roles";

export async function signIn(formData: FormData) {
  const identity = formData.get("email");
  const password = formData.get("password");
  const raw = typeof identity === "string" ? identity.trim() : "";
  // Optional private alias. This NEVER grants a role.
  const email = raw.toLowerCase() === "admin" ? process.env.ADMIN_LOGIN_EMAIL : raw;
  if (typeof email !== "string" || !email.includes("@") || email.length > 254 ||
      typeof password !== "string" || !password || password.length > 1024) {
    redirect("/login?error=invalid");
  }
  if (!process.env.NEXT_PUBLIC_SUPABASE_URL || !process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY) {
    redirect("/login?error=configuration");
  }
  const supabase = await createClient();
  const { error: signInError } = await supabase.auth.signInWithPassword({ email, password });
  if (signInError) redirect("/login?error=invalid");
  const { data: { user }, error: authError } = await supabase.auth.getUser();
  if (authError || !user?.email_confirmed_at) {
    await supabase.auth.signOut();
    redirect("/login?error=invalid");
  }
  const { data: membership, error: roleError } = await supabase
    .from("staff_roles").select("role").eq("user_id", user.id).maybeSingle();
  if (roleError || !isStaffRole(membership?.role)) {
    await supabase.auth.signOut();
    redirect("/login?error=unauthorized");
  }
  redirect(destinationForRole(membership.role));
}

export async function signOut() {
 await clearRemembered();
  if (process.env.NEXT_PUBLIC_SUPABASE_URL && process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY) {
    const supabase = await createClient();
    await supabase.auth.signOut();
  }
  redirect("/login");
}

async function switchDestination(db:ReturnType<typeof isolatedAuth>,id:string){const {data:membership,error}=await db.from("staff_roles").select("role").eq("user_id",id).maybeSingle();return !error&&isStaffRole(membership?.role)?destinationForRole(membership.role):null;}
function switchReady(){return !!process.env.NEXT_PUBLIC_SUPABASE_URL&&!!process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY;}
export async function switchAccount(formData:FormData){
 if(!switchReady())redirect("/switch-account?error=configuration");
 const raw=String(formData.get("email")??"").trim(),password=formData.get("password"),email=raw.toLowerCase()==="admin"?process.env.ADMIN_LOGIN_EMAIL:raw;
 if(!email||email.length>254||!email.includes("@")||typeof password!=="string"||!password||password.length>1024)redirect("/switch-account?error=invalid");
 const db=isolatedAuth();const {data,error}=await db.auth.signInWithPassword({email,password});
 if(error||!data.session||!data.user?.email_confirmed_at)redirect("/switch-account?error=invalid");
 const target=await switchDestination(db,data.user.id);
 if(!target){await db.auth.signOut({scope:"local"});redirect("/switch-account?error=unauthorized");}
 const result=await activate(data.session,data.user,formData.get("remember")==="yes");
 if(result!=="ok"){await db.auth.signOut({scope:"local"});redirect("/switch-account?error="+result);}
 redirect(target);
}
export async function useRememberedAccount(formData:FormData){
 if(!switchReady())redirect("/switch-account?error=configuration");
 const id=String(formData.get("id")??"");const saved=await remembered(id);
 if(!saved)redirect("/switch-account?error=expired");
 const db=isolatedAuth();const {data,error}=await db.auth.refreshSession({refresh_token:saved.refresh});
 if(error||!data.session||data.user?.id!==id||!data.user.email_confirmed_at){await forget(id);redirect("/switch-account?error=expired");}
 const target=await switchDestination(db,id);
 if(!target){await forget(id);await db.auth.signOut({scope:"local"});redirect("/switch-account?error=unauthorized");}
 const result=await activate(data.session,data.user,true);
 if(result!=="ok"){await forget(id);await db.auth.signOut({scope:"local"});redirect("/switch-account?error="+result);}
 redirect(target);
}
export async function removeRememberedAccount(formData:FormData){const id=String(formData.get("id")??"");const saved=await remembered(id);if(saved){await forget(id);if(switchReady()){const db=isolatedAuth();const {data,error}=await db.auth.refreshSession({refresh_token:saved.refresh});if(!error&&data.user?.id===id)await db.auth.signOut({scope:"local"});}}redirect("/switch-account");}
