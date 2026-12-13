import React from "react";
import { renderToStaticMarkup } from "react-dom/server";
import { describe, expect, it } from "vitest";
import { ChatRichText } from "@/components/ChatRichText";

describe("ChatRichText chemistry formulas", () => {
  it("renders LaTeX-like chemistry as Unicode marks without dollar signs", () => {
    const html = renderToStaticMarkup(React.createElement(ChatRichText, { content: "水是 $H_2O$，二氧化碳是 $CO_2$，臭氧是 $O_3$，硫酸根是 $SO_4^{2-}$。" }));
    expect(html).toContain("H₂O");
    expect(html).toContain("CO₂");
    expect(html).toContain("O₃");
    expect(html).toContain("SO₄²⁻");
    expect(html).not.toContain("$");
  });

  it("renders common mathematics without raw LaTeX commands", () => {
    const html = renderToStaticMarkup(React.createElement(ChatRichText, { content: "公式：\\frac{a}{b}、\\sqrt{x}、x^2、\\pi、\\leq、\\sin θ。" }));
    expect(html).toContain("a⁄b");
    expect(html).toContain("√(x)");
    expect(html).toContain("x²");
    expect(html).toContain("π");
    expect(html).toContain("≤");
    expect(html).not.toContain("\\frac");
    expect(html).not.toContain("\\sqrt");
  });
});

describe("ChatRichText links (floating Novi can link to site pages)", () => {
  it("renders an internal [text](/path) link as a plain anchor", () => {
    const html = renderToStaticMarkup(React.createElement(ChatRichText, { content: "去 [題庫大雜燴](/question-bank) 開始刷題。" }));
    expect(html).toContain('<a href="/question-bank"');
    expect(html).toContain("題庫大雜燴");
    expect(html).not.toContain("](/question-bank)");
  });

  it("renders an external link with target _blank and keeps bold working beside it", () => {
    const html = renderToStaticMarkup(React.createElement(ChatRichText, { content: "看 **重點** 和 [說明](https://example.com/help)。" }));
    expect(html).toContain("<strong>");
    expect(html).toContain("重點");
    expect(html).toContain('<a href="https://example.com/help" target="_blank"');
  });

  it("never turns a javascript: URL into a link", () => {
    const html = renderToStaticMarkup(React.createElement(ChatRichText, { content: "不要點 [這裡](javascript:alert(1))。" }));
    expect(html).not.toContain("<a");
    expect(html).toContain("javascript:alert(1)");
  });
});
