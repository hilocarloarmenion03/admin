import StaffChanges from "@/app/components/hq-staff-changes";
export default async function Page({searchParams}:{searchParams:Promise<{result?:string;view?:string;record?:string}>}){const {result,view,record}=await searchParams;return <StaffChanges executive={false} result={result} view={view} record={record}/>;}
