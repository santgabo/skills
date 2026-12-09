---
name: create-svg-avatars
description: Create editable SVG avatars and bot families with expressive geometric shapes, simple eyes, and depth suggested by perspective or overlap. Use for minimalist Grokbot-style mascots, character portraits with capsule eyes, and variations of an avatar in this style.
---

# Create SVG avatars

Draw each avatar as a native vector. Start from the theme, character, and gesture the person asks for. If they only give a theme, pick a silhouette and a gaze direction and move forward. Preserve the traits that identify a character when variants are requested. For a new subject, design an original silhouette.

## Choose the composition

- **Geometric bot.** Build a single recognizable mass, for example a rounded wedge, a flattened disc, a smooth pebble, or a cloud with a few lobes. Use one lead color and two light eyes over a deep tone. See [Breeze](assets/breeze.svg) for an example of volume with a single body fill.
- **Faceted bot.** Add a single side plane from the same color family when showing thickness or a fold matters. Make the plane begin and end at direction changes in the outline. See [Probe](assets/probe.svg) for how the two planes fit together.
- **Portrait.** Build a compact head, soft cheeks, and two dark eyes over lighter skin. Draw back to front: back hair or neck, face, eyes, and a lock of hair or the hat brim. Pick the detail that identifies the subject, for example a hairstyle, headwear, garment, or object. Make it recognizable by its outer shape; if there is an object, it may cover a bottom corner of the bust. For portraits of people or adaptations of artworks, choose one or two of the numbered examples in [`assets/`](assets/) with a similar pose or identifying feature. Start with [Girl with a Pearl Earring](assets/01-vermeer-girl.svg) for a turned pose and a single accent, [Frida](assets/09-frida.svg) for a distinctive hair silhouette, or [Amelia Earhart](assets/29-amelia-earhart.svg) for headwear and accessories.

## Add volume and character

1. Decide which way the character turns or leans. Lay out the body in a 256 × 256 box with breathing room around it. Off-center the peak, flatten an edge, or shift the widest part to support the gesture. Look at the silhouette alone before placing the eyes.
2. For a three-quarter view, shift **the whole eye pair** toward the edge the character looks at. Compress the eye nearest that edge and leave more open surface on the opposite side. As a starting point, make the far eye 65–85% of the near eye's width. In a frontal pose, make them equal. For an upward gaze, raise the pair and arch its axis slightly. For a calm gaze, use a more horizontal, stable pair. Keep a visible gap between the two.
3. Use rounded capsules or solid-fill ovals. Skip mouth, nose, pupils, and outer outlines by default. Check the eyes' contrast against the skin or body, especially with light colors.
4. Get depth from shape and position first. In a portrait, let the hat brim cover the forehead, hair peek out from behind, or a garment tuck under the chin. Use a second flat ink only when it describes a side plane or a specific overlap. Keep the finish matte and the edges clean. Reserve gradients, gloss, bevels, and drop shadows for explicit requests.
5. For a collection, keep the eye type, finish, and visual weight consistent. Vary the silhouette, orientation, and mass distribution. With all avatars in the same color, each should still be identifiable. For variants of the same character, keep its distinctive silhouette and change only what was asked.

## Build and deliver

- Write self-contained SVG with a `viewBox`, a transparent background by default, and a descriptive `<title>`. Group parts that will be edited together under `<g>`. Prefer a few `path`, `rect`, `ellipse`, or `circle` elements with explicit fills. Prefix identifiers per character.
- For a new subject, borrow proportions or layering from the closest example and draw new shapes. For a requested variant of an existing SVG, start from a copy and edit the relevant elements in place so the rest of the drawing stays aligned.
- If a viewer is available, render each SVG at working size and at 32–48 px. If only text can be produced, review the coordinates and deliver the full SVG code in a code block. Check that both eyes, the gaze direction, and the main trait are distinguishable, that the margins are clear, and that the background is the one requested. Thicken, move, or remove details that get lost. Verify the XML is valid and the drawing has no raster images or external dependencies.
- Deliver one editable `.svg` file per character. Add a shared composition if the person asks for it. If they request code, include the full SVG.
