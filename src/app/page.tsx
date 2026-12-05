import { redirect } from "next/navigation";
import { getSession } from "@/server/auth";
import LandingPageClient from "./LandingPageClient";

export const dynamic = "force-dynamic";

export default async function HomePage() {
  const session = await getSession();
  if (session) {
    redirect(session.user.onboarded ? "/dashboard" : "/onboarding");
  }
  return <LandingPageClient />;
}
