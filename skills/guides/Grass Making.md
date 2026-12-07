---
tags: [system, grass, environment, reference]
created: 2026-12-03
---

# Grass Making

> **Label:** `guide-grass` | **From:** reesesbowls (reesesbowls' Claude), 2026-12-03 | **Use when:** adding realistic grass | **Don't use when:** the game has a stylized or low-poly look (such as The Awakening) | **Status:** untested

How to make realistic grass in Roblox Studio and keep it fast. Saved for future games; not tied to one game. See also [Weather Effects](<Weather Effects.md>) and [Free Assets](<Free Assets.md>).

Source: YouTube video transcript. Nothing here has been tested in Studio yet.

## Three types of grass

| Type | Good | Bad |
|---|---|---|
| Roblox terrain grass | Easy, and moves in the wind | Few settings |
| 3D grass (every blade modeled) | High detail | Laggy; the video skips it |
| Decal grass (images on planes) | Looks good, simple to make | Many objects, so it needs optimizing |

## Roblox terrain grass

- Workspace > Terrain > turn on Decoration.
- Only shows on the **Grass** material, not ground, leafy grass, stone and so on.
- Grass length: the highest is about character height; the lowest stays below leg height. The video also says smaller is denser.
- Color: Material Colors > Grass. This changes the ground and the blades.
- Wind: search for the wind setting. Speed is how fast, yaw is the angle, pitch is up or down.
- Wind is the main reason to use it; it's hard to copy on other grass.

## Decal grass

### 1. Make the textures

- Find 4 similar grass images with transparent backgrounds. Check that you're allowed to use them.
- In a photo editor (the transcript says "photo", likely Photopea), make a 512 x 512 project with a transparent background.
- Scale the grass down a little so it isn't close to the top edge.
- To remove a white background:
    - Put a black rectangle behind the image.
    - Use Color to Alpha with the color set to white.
    - Opacity threshold about 75; transparency threshold about 20%. Tweak until clean.
- Export all 4.

### 2. Build the clump in Blender

- Shift+A > Mesh > Plane. Rotate it 90 degrees.
- Shading tab > New. Shift+A > Image Texture. Open a grass image and plug Color into the color input. Alpha is optional here.
- Duplicate with Shift+D, then rotate and spread the planes evenly. Don't make it too dense.
- Drag the top edges across at random so it isn't flat from above.
- Scale planes randomly, but none very small.
- Snap to Edge to line up the bottoms.
- Select all, click a center plane, Ctrl+J to join.
- Select the top vertices and double-tap G to slide them down a little. This stops image bleeding. Do the bottom a tiny bit too.
- File > Export > FBX with Limit to Selected Objects.

Other ways:

- More loop cuts: more depth, but more triangles and little visual gain.
- Many small clumps: follows terrain better, but can look uniform and adds many more objects. Object count causes lag even with the same triangle count.

### 3. Set up in Studio

- Home > Import the FBX. Scale it down if it's huge and give it a clear name.
- MeshPart settings:

| Setting | Value |
|---|---|
| DoubleSided | on |
| RenderFidelity | Performance |
| CollisionFidelity | Box |
| CanCollide | off |
| CanQuery | off |
| CanTouch | off |
| Audio CanCollide (as said in the video) | off |
| CastShadow | off |

- Add a SurfaceAppearance: ColorMap is the grass texture, AlphaMode is Transparency.
- Optional normal map from an online generator: strength 0.5, blur/sharp -1.
- Duplicate the model and swap the ColorMap until there is one per texture (4).
- Duplicate those and darken the SurfaceAppearance color a little for variation. Name each differently.

### 4. Scatter it

- Use the Brush Tool plugin and add every grass model.
- Radius 16 (larger leaves gaps). Spacing 2 to 3 (lower is denser).
- Don't spread all types evenly. Enable about three, paint random strokes, then switch types and fill the gaps until done. This makes natural patches.
- This can place hundreds of objects and lag your PC.

## Optimization

- Turn CastShadow off on all grass. It barely changes the look.
- Make terrain hilly, so occlusion culling skips grass hidden behind hills.
- Add trees, buildings and objects to block views. Avoid big open fields.
- Streaming: a smaller radius loads less. The video tested 300 and saw glitches, and suggests leaving it at the default.
- Brush less densely, or cover less ground.
- The video's scene: about 1 million triangles and 30 draw calls.

## Missing details

- Brush Tool and normal map generator links.
- The creator's free grass assets (in their Discord).
- The video's title, channel and link.
