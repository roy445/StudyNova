import { getMaintenanceState } from "@/server/maintenance";
import RegisterClient from "./RegisterClient";

export const dynamic = "force-dynamic";

export default async function RegisterPage() {
  const maintenance = await getMaintenanceState();
  return <RegisterClient maintenance={maintenance} />;
}
