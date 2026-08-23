// odin-programming extension entry point.
//
// This directory is a pi extension. Its only job is to advertise the
// embedded Odin skill (skills/odin-programming/SKILL.md) so it's discoverable
// as an on-demand reference skill.

import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

const baseDir = dirname(fileURLToPath(import.meta.url));

// Opt-in debug shim. Set ODIN_EXT_DEBUG=1 to emit.
const DEBUG = !!process.env.ODIN_EXT_DEBUG;
function dbg(label: string, extra?: unknown): void {
  if (!DEBUG) return;
  const detail = extra === undefined ? "" : " " + (typeof extra === "string" ? extra : JSON.stringify(extra));
  process.stderr.write(`[odin-ext] ${label}${detail}\n`);
}

// ── extension entry point ──────────────────────────────────────────────────

export default function (pi: ExtensionAPI) {
  // Advertise the embedded Odin skill shipped alongside this extension.
  pi.on("resources_discover", () => {
    dbg("resources_discover -> skills/", join(baseDir, "skills"));
    return { skillPaths: [join(baseDir, "skills")] };
  });
}
