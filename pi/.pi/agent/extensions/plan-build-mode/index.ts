/**
 * Plan / Build Mode Extension
 *
 * Toggle between plan mode (read-only analysis) and build mode (full access).
 * - Plan mode: only read tools available, no destructive operations
 * - Build mode: full tool access, can write code and make changes
 *
 * Commands:
 *   /mode      - Toggle between plan and build mode
 *   /plan      - Alias for switching to plan mode
 *   /build     - Alias for switching to build mode
 *
 * Shortcuts:
 *   Ctrl+Shift+M - Toggle mode
 */

import type { ExtensionAPI, ExtensionContext } from "@earendil-works/pi-coding-agent";
import { Key } from "@mariozechner/pi-tui";

const PLAN_TOOLS = ["read", "bash", "grep", "find", "ls"];
const BUILD_TOOLS = ["read", "bash", "edit", "write"];

export default function planBuildMode(pi: ExtensionAPI): void {
  let isPlanMode = false;

  function setMode(plan: boolean, ctx?: ExtensionContext): void {
    isPlanMode = plan;
    pi.setActiveTools(isPlanMode ? PLAN_TOOLS : BUILD_TOOLS);

    if (ctx?.hasUI) {
      if (isPlanMode) {
        ctx.ui.setStatus("mode", ctx.ui.theme.fg("warning", "⏸ PLAN MODE"));
        ctx.ui.notify("🔍 Plan mode - read only. No changes allowed.", "info");
      } else {
        ctx.ui.setStatus("mode", ctx.ui.theme.fg("success", "▶ BUILD MODE"));
        ctx.ui.notify("⚡ Build mode - full access.", "info");
      }
    }
  }

  function toggleMode(ctx?: ExtensionContext): void {
    setMode(!isPlanMode, ctx);
  }

  // --- Shortcuts ---

  pi.registerShortcut(Key.ctrlShift("m"), {
    description: "Toggle plan/build mode",
    handler: async (ctx) => toggleMode(ctx),
  });

  // --- Commands ---

  pi.registerCommand("mode", {
    description: "Toggle between plan mode and build mode",
    handler: async (_args, ctx) => toggleMode(ctx),
  });

  pi.registerCommand("plan", {
    description: "Switch to plan mode (read-only)",
    handler: async (_args, ctx) => setMode(true, ctx),
  });

  pi.registerCommand("build", {
    description: "Switch to build mode (full access)",
    handler: async (_args, ctx) => setMode(false, ctx),
  });

  // --- Block destructive operations in plan mode ---

  pi.on("tool_call", async (event, ctx) => {
    if (!isPlanMode) return;

    // Block write/edit tools entirely
    if (event.toolName === "write" || event.toolName === "edit") {
      return {
        block: true,
        reason:
          "⏸ Plan mode is active - file modifications are disabled.\n" +
          "Run /build to switch to build mode.",
      };
    }

    // Block destructive bash commands
    if (event.toolName === "bash") {
      const cmd = (event.input.command as string) || "";
      const destructive =
        /(\b(rm|rmdir|mv|cp|mkdir|touch|chmod|chown|ln|dd|shred)\b)/i.test(cmd) ||
        /(^|[^<])>(>)?/.test(cmd) ||
        /\b(sudo|su|kill|pkill|reboot|shutdown)\b/i.test(cmd) ||
        /\b(npm|yarn|pnpm|pip|apt|brew)\s+(install|uninstall|update|remove|add)\b/i.test(cmd) ||
        /\bgit\s+(add|commit|push|pull|merge|rebase|reset|checkout|branch\s+-[dD]|stash|cherry-pick|init|clone)\b/i.test(
          cmd,
        ) ||
        /\b(vim?|nano|emacs|code|subl)\b/i.test(cmd);

      if (destructive) {
        return {
          block: true,
          reason:
            `⏸ Plan mode - blocked destructive command:\n` +
            `  ${cmd}\n\n` +
            `Run /build to switch to build mode.`,
        };
      }
    }
  });

  // --- Inject mode context before each turn ---

  pi.on("before_agent_start", async () => {
    if (isPlanMode) {
      return {
        message: {
          customType: "mode-context",
          content: `[PLAN MODE ACTIVE]

You are in plan mode - a read-only exploration mode for safe code analysis.

RESTRICTIONS:
- You can ONLY use: read, bash, grep, find, ls
- You CANNOT use: edit, write, or any file modification tools
- Bash commands are restricted to read-only operations

INSTRUCTIONS:
- Analyze the codebase and understand the problem
- Ask clarifying questions if needed
- Create a detailed plan with numbered steps
- DO NOT make any changes - just explore and plan
- When you're ready, tell the user to run /build to switch modes`,
          display: false,
        },
      };
    }

    return {
      message: {
        customType: "mode-context",
        content: `[BUILD MODE ACTIVE]

You are in build mode - full tool access is available.

INSTRUCTIONS:
- All tools are available for making changes
- Execute the plan and implement solutions
- You can create, edit, and modify files`,
        display: false,
      },
    };
  });

  // --- Restore mode on session resume ---

  pi.on("session_start", async (_event, ctx) => {
    const entries = ctx.sessionManager.getEntries();
    const modeEntry = entries
      .filter((e: any) => e.type === "custom" && e.customType === "plan-build-mode")
      .pop() as { data?: { planMode: boolean } } | undefined;

    if (modeEntry?.data) {
      setMode(modeEntry.data.planMode, ctx);
    } else {
      // Default to build mode
      setMode(false, ctx);
    }
  });

  // --- Persist mode state ---

  pi.on("turn_end", async () => {
    pi.appendEntry("plan-build-mode", { planMode: isPlanMode });
  });
}
