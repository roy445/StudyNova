import { getMaintenanceState } from "@/server/maintenance";
import LoginClient from "./LoginClient";

export const dynamic = "force-dynamic";

export default async function LoginPage() {
  const maintenance = await getMaintenanceState();
  return <LoginClient maintenance={maintenance} />;
}
