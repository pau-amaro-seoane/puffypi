// Fallback TypeScript loader for Node.js builds compiled --without-amaro
// (where process.features.typescript is false, such as some Linux/OpenBSD packages).
// Usage: NODE_OPTIONS="--import ./ts-loader.mjs" npm run build
import { readFileSync } from "node:fs";
import { createRequire, registerHooks } from "node:module";
import { fileURLToPath } from "node:url";

if (!process.features.typescript) {
	const require = createRequire(new URL("./package.json", import.meta.url));
	const { transformSync } = require("esbuild");

	registerHooks({
		load(url, context, nextLoad) {
			if (url.startsWith("file://") && /\.(?:ts|mts|cts)$/.test(url)) {
				const filename = fileURLToPath(url);
				const source = readFileSync(filename, "utf8");
				const { code } = transformSync(source, {
					loader: "ts",
					format: "esm",
					sourcefile: filename,
					target: "node22",
				});
				return {
					format: "module",
					shortCircuit: true,
					source: code,
				};
			}
			return nextLoad(url, context);
		},
	});
}
