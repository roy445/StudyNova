import { describe, expect, it } from "vitest";
import { COACH_VOICE_PROFILES, pickWarmVoice, speakWarmly } from "../src/lib/warm-voice";

function fakeVoice(name: string, lang: string, isDefault = false): SpeechSynthesisVoice {
  return { name, lang, default: isDefault, localService: true, voiceURI: name } as unknown as SpeechSynthesisVoice;
}

describe("pickWarmVoice", () => {
  it("prefers a natural Google voice for Ivy (en-GB)", () => {
    const voices = [
      fakeVoice("Microsoft David Desktop", "en-US"),
      fakeVoice("Google UK English Female", "en-GB"),
      fakeVoice("Google US English", "en-US"),
    ];
    const choice = pickWarmVoice(voices, "ivy");
    expect(choice.voice?.name).toBe("Google UK English Female");
    expect(choice.quality).toBe("natural");
    expect(choice.note).toContain("自然語音");
  });

  it("prefers a Microsoft Online natural voice for Victor (en-US)", () => {
    const voices = [
      fakeVoice("Google UK English Female", "en-GB"),
      fakeVoice("Microsoft Ryan Online (Natural) - English (United States)", "en-US"),
    ];
    const choice = pickWarmVoice(voices, "victor");
    expect(choice.voice?.name).toContain("Ryan");
    expect(choice.quality).toBe("natural");
  });

  it("an admin voice-name preference wins outright", () => {
    const voices = [fakeVoice("Google UK English Female", "en-GB"), fakeVoice("Samantha", "en-US")];
    const choice = pickWarmVoice(voices, "ivy", "samantha");
    expect(choice.voice?.name).toBe("Samantha");
  });

  it("falls back honestly to a standard voice when no natural voice exists", () => {
    const voices = [fakeVoice("Microsoft David Desktop", "en-US", true)];
    const choice = pickWarmVoice(voices, "victor");
    expect(choice.quality).toBe("standard");
    expect(choice.note).toContain("比較生硬");
  });

  it("reports unavailable when there are no voices at all", () => {
    const choice = pickWarmVoice([], "ivy");
    expect(choice.quality).toBe("unavailable");
    expect(choice.voice).toBeNull();
  });

  it("reports unavailable when no English voice exists", () => {
    const voices = [fakeVoice("Microsoft Mei Desktop", "zh-TW")];
    const choice = pickWarmVoice(voices, "ivy");
    expect(choice.quality).toBe("unavailable");
  });
});

describe("coach voice profiles", () => {
  it("Ivy is British, Victor is American, both slightly slower than default", () => {
    expect(COACH_VOICE_PROFILES.ivy.lang).toBe("en-GB");
    expect(COACH_VOICE_PROFILES.victor.lang).toBe("en-US");
    expect(COACH_VOICE_PROFILES.ivy.rate).toBeLessThan(1);
    expect(COACH_VOICE_PROFILES.victor.rate).toBeLessThan(1);
    expect(COACH_VOICE_PROFILES.ivy.pitch).toBeGreaterThan(COACH_VOICE_PROFILES.victor.pitch);
  });

  it("speakWarmly fails honestly with no window (node test env)", () => {
    let errored = false;
    const cancel = speakWarmly({
      text: "Hello there.",
      coach: "ivy",
      choice: { voice: null, quality: "unavailable", displayName: "", note: "" },
      onError: () => {
        errored = true;
      },
    });
    expect(typeof cancel).toBe("function");
    expect(errored).toBe(true);
  });
});
