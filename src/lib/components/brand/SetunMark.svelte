<script lang="ts">
import type { HTMLImgAttributes } from "svelte/elements";
import { asset } from "$app/paths";

/**
 * The Setun mark: a punched access card with minus, zero and plus, the three
 * states of the balanced ternary the 1958 Setun computer was built on.
 *
 * This is the small version, drawn for about 64 px and below, and the same file
 * as the favicon. `static/setun-mark.svg` is the full one. It has its own
 * border and colours, so it looks the same on both themes.
 */
interface Props extends Omit<HTMLImgAttributes, "src" | "alt" | "width" | "height"> {
  /** Rendered pixel size. Ignored when a sizing class is supplied. */
  size?: number;
  /**
   * Accessible name. Empty marks the mark decorative, which is correct whenever
   * it sits beside the wordmark — a screen reader should not read it twice.
   */
  title?: string;
}

let { size = 32, title = "", ...rest }: Props = $props();
</script>

<img src={asset("setun-mark-small.svg")} alt={title} width={size} height={size} {...rest}>
