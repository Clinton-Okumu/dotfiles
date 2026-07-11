/**
 * Categorized Model Selector
 *
 * Replaces the flat model list with a grouped-by-provider two-step selector.
 * Usage:
 *   /models        - Open categorized model browser
 *   Ctrl+Shift+L   - Quick shortcut to open it
 */

import type {
	ExtensionAPI,
	ExtensionContext,
} from "@mariozechner/pi-coding-agent";
import {
	Container,
	SelectList,
	type SelectItem,
	Spacer,
	Text,
} from "@mariozechner/pi-tui";
import type { Model } from "@mariozechner/pi-ai";

// ─── Provider Display Names ────────────────────────────────────────────────
// Human-readable names for known providers
const PROVIDER_NAMES: Record<string, string> = {
	"amazon-bedrock": "Amazon Bedrock",
	"ant-ling": "Ant Ling",
	anthropic: "Anthropic",
	"azure-openai-responses": "Azure OpenAI",
	"cloudflare-ai-gateway": "Cloudflare AI Gateway",
	"cloudflare-workers-ai": "Cloudflare Workers AI",
	cerebras: "Cerebras",
	deepseek: "DeepSeek",
	fireworks: "Fireworks",
	"github-copilot": "GitHub Copilot",
	google: "Google Gemini",
	"google-vertex": "Google Vertex",
	groq: "Groq",
	huggingface: "Hugging Face",
	"kimi-coding": "Kimi For Coding",
	minimax: "MiniMax",
	"minimax-cn": "MiniMax (China)",
	mistral: "Mistral",
	moonshotai: "Moonshot AI",
	"moonshotai-cn": "Moonshot AI (China)",
	nvidia: "NVIDIA NIM",
	openai: "OpenAI",
	"openai-codex": "OpenAI Codex",
	opencode: "OpenCode Zen",
	"opencode-go": "OpenCode Go",
	openrouter: "OpenRouter",
	together: "Together AI",
	"vercel-ai-gateway": "Vercel AI Gateway",
	xai: "xAI",
	xiaomi: "Xiaomi MiMo",
	"xiaomi-token-plan-cn": "Xiaomi (China)",
	"xiaomi-token-plan-ams": "Xiaomi (Amsterdam)",
	"xiaomi-token-plan-sgp": "Xiaomi (Singapore)",
	zai: "ZAI Coding Plan",
	"zai-coding-cn": "ZAI Coding Plan (China)",
};

function getProviderLabel(provider: string): string {
	return PROVIDER_NAMES[provider] ?? provider;
}

function getProviderSortKey(provider: string): string {
	// "opencode-go" → "opencodego" for stable sort
	return provider.replace(/[^a-z0-9]/gi, "").toLowerCase();
}

// ─── Main Selector ─────────────────────────────────────────────────────────

async function showCategorizedModelSelector(
	_pi: ExtensionAPI,
	ctx: ExtensionContext,
): Promise<void> {
	const registry = ctx.modelRegistry;
	registry.refresh();

	// Check for load errors
	const error = registry.getError();
	if (error) {
		ctx.ui.notify(`models.json error: ${error}`, "warning");
	}

	const allModels: Model<any>[] = registry.getAll();
	const availableModels: Model<any>[] = registry.getAvailable();

	if (allModels.length === 0) {
		ctx.ui.notify("No models found. Use /login to add providers.", "warning");
		return;
	}

	// Group by provider
	const providerGroups = new Map<string, Model<any>[]>();
	for (const model of allModels) {
		const p = model.provider;
		if (!providerGroups.has(p)) providerGroups.set(p, []);
		providerGroups.get(p)!.push(model);
	}

	// Sort providers (current provider first, then alphabetically)
	const currentProvider = ctx.model?.provider;
	const sortedProviders = [...providerGroups.keys()].sort((a, b) => {
		if (a === currentProvider) return -1;
		if (b === currentProvider) return 1;
		return getProviderSortKey(a).localeCompare(getProviderSortKey(b));
	});

	// ─── Step 1: Pick a provider ──────────────────────────────────────────
	const provider = await pickProvider(
		ctx,
		sortedProviders,
		providerGroups,
		availableModels,
	);

	if (!provider) return; // cancelled

	// ─── Step 2: Pick a model ─────────────────────────────────────────────
	const models = provider === "__all__" ? allModels : providerGroups.get(provider)!;
	const model = await pickModel(ctx, provider === "__all__" ? null : provider, models, availableModels);

	if (!model) {
		// User pressed back — restart from provider picker
		return showCategorizedModelSelector(_pi, ctx);
	}

	// Set the model
	const success = await _pi.setModel(model);
	if (!success) {
		ctx.ui.notify(
			`No API key available for ${model.provider}/${model.id}`,
			"error",
		);
	}
}

// ─── Provider Picker ───────────────────────────────────────────────────────

async function pickProvider(
	ctx: ExtensionContext,
	providers: string[],
	groups: Map<string, Model<any>[]>,
	available: Model<any>[],
): Promise<string | null> {
	const theme = ctx.ui.theme;

	const items: SelectItem[] = [];

	// "All models" option at the top
	const totalCount = [...groups.values()].reduce((s, m) => s + m.length, 0);
	const totalAvailable = available.length;
	items.push({
		value: "__all__",
		label: "✦ All Models",
		description: `${totalCount} total · ${totalAvailable} available`,
	});

	// Provider entries
	for (const provider of providers) {
		const groupModels = groups.get(provider)!;
		const availableCount = groupModels.filter((m) =>
			available.some((a) => a.id === m.id && a.provider === m.provider),
		).length;
		const label = getProviderLabel(provider);
		const modelCount = groupModels.length;

		items.push({
			value: provider,
			label,
			description: `${modelCount} model${modelCount !== 1 ? "s" : ""}${availableCount > 0 ? ` · ${availableCount} available` : ""}`,
		});
	}

	return ctx.ui.custom<string | null>((tui, _t, _kb, done) => {
		const container = new Container();

		container.addChild(
			new Text(
				theme.fg("accent", theme.bold("Select Provider")),
				1,
				1,
			),
		);
		container.addChild(new Spacer(1));

		const selectList = new SelectList(
			items,
			Math.min(items.length, 18),
			{
				selectedPrefix: (t) => theme.fg("accent", t),
				selectedText: (t) => theme.fg("accent", t),
				description: (t) => theme.fg("muted", t),
				scrollInfo: (t) => theme.fg("dim", t),
				noMatch: (t) => theme.fg("warning", t),
			},
		);

		selectList.onSelect = (item) => done(item.value);
		selectList.onCancel = () => done(null);
		container.addChild(selectList);
		container.addChild(new Spacer(1));
		container.addChild(
			new Text(
				theme.fg("dim", "↑↓ navigate · enter select · esc cancel"),
				1,
				0,
			),
		);

		return {
			render: (w) => container.render(w),
			invalidate: () => container.invalidate(),
			handleInput: (data) => {
				selectList.handleInput(data);
				tui.requestRender();
			},
		};
	});
}

// ─── Model Picker ──────────────────────────────────────────────────────────

async function pickModel(
	ctx: ExtensionContext,
	provider: string | null,
	models: Model<any>[],
	available: Model<any>[],
): Promise<Model<any> | null> {
	const theme = ctx.ui.theme;

	// Sort: current model first, then reasoning models, then rest
	const currentModel = ctx.model;
	const sortedModels = [...models].sort((a, b) => {
		if (currentModel && a.id === currentModel.id && a.provider === currentModel.provider) return -1;
		if (currentModel && b.id === currentModel.id && b.provider === currentModel.provider) return 1;
		if (a.reasoning && !b.reasoning) return -1;
		if (!a.reasoning && b.reasoning) return 1;
		return a.id.localeCompare(b.id);
	});

	const providerLabel = provider ? getProviderLabel(provider) : "All Providers";

	const items: SelectItem[] = sortedModels.map((model) => {
		const isAvailable = available.some(
			(a) => a.id === model.id && a.provider === model.provider,
		);
		const tags: string[] = [];
		if (model.reasoning) tags.push("🧠 thinking");
		if (model.input.includes("image")) tags.push("📷 vision");
		if (isAvailable && model.provider === "opencode-go") tags.push("✨");

		// Show name as description if it differs from id
		const desc =
			model.name !== model.id
				? `${model.name}${tags.length > 0 ? ` · ${tags.join(" ")}` : ""}`
				: tags.length > 0
					? tags.join(" · ")
					: undefined;

		// Tag unavailable models
		const label = isAvailable
			? model.id
			: `${model.id} ${theme.fg("dim", "(no key)")}`;

		return {
			value: `${model.provider}/${model.id}`,
			label,
			description: desc,
		};
	});

	// Add "Back" option at the top
	items.unshift({
		value: "__back__",
		label: theme.fg("accent", "← Back to providers"),
		description: undefined,
	});

	return ctx.ui.custom<Model<any> | null>((tui, _t, _kb, done) => {
		const container = new Container();

		// Header
		container.addChild(
			new Text(
				theme.fg("accent", theme.bold(`Models — ${providerLabel}`)),
				1,
				1,
			),
		);
		container.addChild(
			new Text(
				theme.fg("dim", `${sortedModels.length} model${sortedModels.length !== 1 ? "s" : ""}`),
				1,
				0,
			),
		);
		container.addChild(new Spacer(1));

		const selectList = new SelectList(
			items,
			Math.min(items.length, 18),
			{
				selectedPrefix: (t) => theme.fg("accent", t),
				selectedText: (t) => theme.fg("accent", t),
				description: (t) => theme.fg("muted", t),
				scrollInfo: (t) => theme.fg("dim", t),
				noMatch: (t) => theme.fg("warning", t),
			},
		);

		selectList.onSelect = (item) => {
			if (item.value === "__back__") {
				done(null); // null = go back
				return;
			}
			const model = sortedModels.find(
				(m) => `${m.provider}/${m.id}` === item.value,
			);
			done(model ?? null);
		};
		selectList.onCancel = () => done(null);
		container.addChild(selectList);
		container.addChild(new Spacer(1));
		container.addChild(
			new Text(
				theme.fg("dim", "↑↓ navigate · enter select · esc back"),
				1,
				0,
			),
		);

		return {
			render: (w) => container.render(w),
			invalidate: () => container.invalidate(),
			handleInput: (data) => {
				selectList.handleInput(data);
				tui.requestRender();
			},
		};
	});
}

// ─── Extension Entry Point ─────────────────────────────────────────────────

export default function (pi: ExtensionAPI) {
	// Register /models command
	pi.registerCommand("models", {
		description: "Browse and select models grouped by provider",
		handler: async (_args, ctx) => {
			await showCategorizedModelSelector(pi, ctx);
		},
	});

	// Register keyboard shortcut (Ctrl+Shift+L)
	pi.registerShortcut("ctrl+shift+l", {
		description: "Open categorized model selector",
		handler: async (ctx) => {
			await showCategorizedModelSelector(pi, ctx);
		},
	});
}
