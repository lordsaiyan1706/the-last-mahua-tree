class_name Snapshot
## Saves what the window shows. The HDR 2D viewport is linear: the window converts for display, a file has to be converted here.

static func save(viewport: Viewport, path: String) -> Error:
	var image := viewport.get_texture().get_image()
	image.convert(Image.FORMAT_RGBF)
	var values := image.get_data().to_float32_array()
	for i in values.size():
		var v := clampf(values[i], 0.0, 1.0)
		values[i] = v * 12.92 if v < 0.0031308 else 1.055 * pow(v, 1.0 / 2.4) - 0.055
	image = Image.create_from_data(image.get_width(), image.get_height(), false, Image.FORMAT_RGBF, values.to_byte_array())
	image.convert(Image.FORMAT_RGB8)
	return image.save_png(path)
