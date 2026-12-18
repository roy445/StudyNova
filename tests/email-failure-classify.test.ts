import { describe, expect, it } from "vitest";
import { smtpFailureReason } from "@/server/email";

describe("smtpFailureReason classification", () => {
  it("452 mailbox full is recipient problem, not password", () => {
    const f = smtpFailureReason({ code: "EENVELOPE", responseCode: 452, response: "452 4.2.2 The recipient's inbox is out of storage space." });
    expect(f.category).toBe("mailbox_full");
    expect(f.reason).toContain("不用改密碼");
  });
  it("550 5.1.1 address invalid", () => {
    expect(smtpFailureReason({ code: "EENVELOPE", responseCode: 550, response: "550 5.1.1 User unknown" }).category).toBe("address_invalid");
  });
  it("550 5.7.1 blocked", () => {
    expect(smtpFailureReason({ code: "EENVELOPE", responseCode: 550, response: "550 5.7.1 Message rejected" }).category).toBe("blocked");
  });
  it("421 rate limited", () => {
    expect(smtpFailureReason({ code: "EENVELOPE", responseCode: 421, response: "421 4.7.0 Try again later" }).category).toBe("rate_limited");
  });
  it("other 4xx temporary", () => {
    expect(smtpFailureReason({ code: "EENVELOPE", responseCode: 450, response: "450 mailbox busy" }).category).toBe("temporary");
  });
  it("535 5.7.8 auth wins over blocked", () => {
    expect(smtpFailureReason({ code: "EAUTH", responseCode: 535, response: "535 5.7.8 Bad credentials" }).category).toBe("auth");
  });
  it("connection", () => {
    expect(smtpFailureReason({ code: "ECONNECTION" }).category).toBe("connection");
  });
  it("unknown does not blame password first", () => {
    const f = smtpFailureReason({ code: "EUNKNOWN" });
    expect(f.category).toBe("unknown");
    expect(f.reason).toContain("不要先改密碼");
  });
});
