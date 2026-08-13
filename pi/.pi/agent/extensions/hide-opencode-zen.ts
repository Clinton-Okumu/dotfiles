/**
 * Hide OpenCode Zen providers
 *
 * The OpenCode Zen plan (`opencode`) is a separate subscription from the
 * OpenCode Go plan (`opencode-go`). To avoid duplicate model entries and
 * confusion, this extension removes all models from the Zen provider so
 * only `opencode-go` remains visible.
 */

import type { ExtensionAPI } from "@mariozechner/pi-coding-agent";

export default function (pi: ExtensionAPI) {
	// Replacing the provider's model list with an empty array hides it from
	// the model selector while leaving the Go plan untouched.
	pi.registerProvider("opencode", {
		models: [],
	});
}
