import StaffWorkspace from "../staff/staff-workspace";
import Permissions from "@/app/components/hq-permissions";
export default async function Page({searchParams}:{searchParams:Promise<{result?:string;view?:string;record?:string}>}){const {result,view,record}=await searchParams;if(!view||view==="directory")return <StaffWorkspace permissions/>;return <Permissions executive={false} result={result} view={view} record={record}/>;}
