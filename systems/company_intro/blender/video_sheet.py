# Contact sheet of a Studio recording, made in Blender (no ffmpeg on this PC): sheet_video(path, frames, cols, out, w)
import bpy, os, numpy as np
def sheet_video(vid, frames, cols, out, w=480):
    clip = bpy.data.movieclips.load(vid); W, H = clip.size[:]; bpy.data.movieclips.remove(clip); h = int(w * H / W)
    old = bpy.context.window.scene; s = bpy.data.scenes.new("VS"); s.sequence_editor_create()
    st = s.sequence_editor.sequences.new_movie("v", vid, 1, 1); bpy.context.window.scene = s
    s.render.resolution_x, s.render.resolution_y, s.render.resolution_percentage = W, H, max(1, round(100 * w / W))
    w, h = int(W * s.render.resolution_percentage / 100), int(H * s.render.resolution_percentage / 100)
    s.view_settings.view_transform = "Standard"; s.render.image_settings.file_format = "PNG"
    n = (len(frames) + cols - 1) // cols; A = np.zeros((n * h, cols * w, 4), np.float32); A[..., 3] = 1
    for i, f in enumerate(frames):
        st.frame_start = 2 - int(f); s.frame_set(1); s.render.filepath = os.path.join(bpy.app.tempdir, "vf.png")
        bpy.ops.render.render(write_still=True, scene=s.name)
        im = bpy.data.images.load(s.render.filepath, check_existing=False); a = np.empty(im.size[0] * im.size[1] * 4, np.float32); im.pixels.foreach_get(a)
        a = a.reshape(im.size[1], im.size[0], 4)[:h, :w]; bpy.data.images.remove(im)
        r, c = n - 1 - i // cols, i % cols; A[r * h:r * h + a.shape[0], c * w:c * w + a.shape[1]] = a
    im = bpy.data.images.new("sheet", cols * w, n * h); im.pixels.foreach_set(A.ravel()); im.filepath_raw = out; im.file_format = "PNG"; im.save()
    bpy.data.images.remove(im); bpy.context.window.scene = old; bpy.data.scenes.remove(s)
