declare module "subset-font" {
  export default function subsetFont(
    originalFont: Buffer | Uint8Array,
    text: string,
    options?: { targetFormat?: string },
  ): Promise<Buffer>;
}
