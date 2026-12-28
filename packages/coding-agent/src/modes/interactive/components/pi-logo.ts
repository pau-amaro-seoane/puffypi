import { backgroundAnsi, foregroundAnsi, isAppleTerminalSession, rgbColor } from "@earendil-works/pi-tui";
import { theme } from "../theme/theme.ts";

// PuffyPi palette: OpenBSD Puffy gold body, amber spikes, bright eye, navy pupil, ocean-blue tail fin.
const PUFFY_GOLD = rgbColor(245, 200, 66);
const PUFFY_SPIKE = rgbColor(224, 140, 48);
const PUFFY_EYE = rgbColor(245, 248, 250);
const PUFFY_PUPIL = rgbColor(28, 42, 68);
const PUFFY_FIN = rgbColor(102, 178, 214);
const RESET = "\x1b[0m";

/**
 * The PuffyPi logo: 6 cells wide and 2 lines tall (OpenBSD Puffy blowfish).
 * Each cell shows two square pixels with half blocks:
 *
 *   .   .   spike gold  spike .
 *   fin gold gold eye   pupil spike
 *   fin gold gold gold  gold  gold
 *   .   .   spike gold  spike .
 *
 * The brand colors stay fixed across themes; they follow the terminal's color mode.
 */
export function piLogoLines(): [string, string] {
	const mode = theme.getColorMode();
	const fg = (color: typeof PUFFY_GOLD) => foregroundAnsi(color, mode);
	const bg = (color: typeof PUFFY_GOLD) => backgroundAnsi(color, mode);
	const top = [
		`${fg(PUFFY_FIN)}▄${RESET}`,
		`${fg(PUFFY_GOLD)}▄${RESET}`,
		`${fg(PUFFY_SPIKE)}${bg(PUFFY_GOLD)}▀${RESET}`,
		`${fg(PUFFY_GOLD)}${bg(PUFFY_EYE)}▀${RESET}`,
		`${fg(PUFFY_SPIKE)}${bg(PUFFY_PUPIL)}▀${RESET}`,
		`${fg(PUFFY_SPIKE)}▄${RESET}`,
	].join("");
	const bottom = [
		`${fg(PUFFY_FIN)}▀${RESET}`,
		`${fg(PUFFY_GOLD)}▀${RESET}`,
		`${fg(PUFFY_GOLD)}${bg(PUFFY_SPIKE)}▀${RESET}`,
		`${fg(PUFFY_GOLD)}█${RESET}`,
		`${fg(PUFFY_GOLD)}${bg(PUFFY_SPIKE)}▀${RESET}`,
		`${fg(PUFFY_GOLD)}▀${RESET}`,
	].join("");
	return [top, bottom];
}

/**
 * Whether the terminal renders the half-block logo correctly. Apple Terminal draws gaps between rows and
 * misaligns the half blocks, so it gets the text wordmark instead.
 */
export function supportsPiLogo(): boolean {
	return !isAppleTerminalSession();
}

/** Text fallback for the logo: "PuffyPi" with Puffy's gold and ocean blue. */
export function piWordmark(): string {
	const mode = theme.getColorMode();
	return `${foregroundAnsi(PUFFY_GOLD, mode)}Puffy${RESET}${foregroundAnsi(PUFFY_FIN, mode)}Pi${RESET}`;
}
