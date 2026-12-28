extends Node

func texture(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var imported := load(path)
		if imported is Texture2D:
			return imported
	var image := Image.new()
	var err := image.load(path)
	if err != OK:
		err = image.load(ProjectSettings.globalize_path(path))
	if err != OK:
		push_error("Could not load art: " + path)
		return null
	return ImageTexture.create_from_image(image)
