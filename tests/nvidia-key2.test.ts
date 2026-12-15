import { readFileSync } from "node:fs";
import { afterEach, describe, expect, it } from "vitest";
import { isNvidiaProvider, nvidiaApiKeyCount, providerConfigs } from "../src/server/ai";

const saved = { ...process.env };
afterEach(() => {
  process.env = { ...saved };
});

describe("second NVIDIA API key (NVIDIA_API_KEY_2)", () => {
  it("registers nvidia_2 right after nvidia, before other providers", () => {
    process.env.NVIDIA_API_KEY = "key-one";
    process.env.NVIDIA_API_KEY_2 = "key-two";
    const configs = providerConfigs().filter((c) => c.apiKey);
    expect(configs[0].name).toBe("nvidia");
    expect(configs[1].name).toBe("nvidia_2");
    expect(configs[1].apiKey).toBe("key-two");
    expect(configs[1].model).toBe(configs[0].model);
    expect(configs[1].priority).toBeGreaterThan(configs[0].priority);
    expect(nvidiaApiKeyCount()).toBe(2);
  });

  it("works with only the second key set", () => {
    delete process.env.NVIDIA_API_KEY;
    process.env.NVIDIA_API_KEY_2 = "key-two";
    const nvidia = providerConfigs().filter((c) => isNvidiaProvider(c.name) && c.apiKey);
    expect(nvidia.map((c) => c.name)).toEqual(["nvidia_2"]);
    expect(nvidiaApiKeyCount()).toBe(1);
  });

  it("treats both keys as the NVIDIA family for endpoint/timeout/routing", () => {
    expect(isNvidiaProvider("nvidia")).toBe(true);
    expect(isNvidiaProvider("nvidia_2")).toBe(true);
    expect(isNvidiaProvider("gemini_1")).toBe(false);
    const src = readFileSync(new URL("../src/server/ai.ts", import.meta.url), "utf8");
    // No routing decision may key off the first key alone.
    expect(src).not.toContain('.name === "nvidia"');
    // providerOverride/force "nvidia" includes both keys so rotation applies.
    expect(src).toContain('req.providerOverride === "nvidia" && isNvidiaProvider(c.name)');
    // Second key is redacted from provider error reasons like the first.
    expect(src).toContain("process.env.NVIDIA_API_KEY_2, process.env.OPENAI_API_KEY");
  });

  it("documents the exact env var name", () => {
    const env = readFileSync(new URL("../.env.example", import.meta.url), "utf8");
    const readme = readFileSync(new URL("../README.md", import.meta.url), "utf8");
    expect(env).toContain("\nNVIDIA_API_KEY_2=");
    expect(readme).toContain("`NVIDIA_API_KEY_2`");
  });
});
