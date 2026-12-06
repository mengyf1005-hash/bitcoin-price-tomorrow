import { mkdirSync, writeFileSync } from "node:fs";
import { join } from "node:path";

// Bitcoin Price Tomorrow: One Number, One Reason
// Entry: one exact Bitcoin closing price for Dec 7, 2026 (USD) plus one
// sentence of reasoning, on a single line. Deterministic: no network,
// no randomness, no clock reads. The line is a fixed constant.

const LINE =
  "$45,250 — the record liquidation flush left Bitcoin oversold, so Monday's US session after the crash brings dip-buying back toward Friday's recovery high while quantum fears cap a bigger rally.";

const outDir = process.env.MAKEFUN_OUTPUT_DIR ?? "/output";
mkdirSync(outDir, { recursive: true });
writeFileSync(join(outDir, "entry.txt"), LINE, "utf-8");
