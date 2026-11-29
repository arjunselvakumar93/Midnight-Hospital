extends RefCounted
## Original deterministic texture palette shared by every modular prop.
var cache: Dictionary = {}

func get_material(kind: String) -> StandardMaterial3D:
	if cache.has(kind):
		return cache[kind]
	if ResourceLoader.exists("res://materials/"+kind+".res"):
		cache[kind] = load("res://materials/"+kind+".res")
		return cache[kind]
	var colors := {"skin": Color("6c796c"),"wall": Color("7a8b83"), "tile": Color("65756e"), "metal": Color("556564"), "rust": Color("685044"), "wood": Color("4a443a"), "fabric": Color("344f4c"), "linen": Color("a4aaa0"), "paper": Color("b9b7a0"), "black": Color("172323"), "red": Color("792e31"), "glass": Color("344955"), "screen": Color("315e59"), "glow": Color("81c9b4"), "stain": Color("29342e")}
	var base: Color = colors.get(kind, Color.GRAY)
	var image := Image.create(128,128,false,Image.FORMAT_RGBA8)
	var rough := Image.create(128,128,false,Image.FORMAT_RGB8)
	var normal := Image.create(128,128,false,Image.FORMAT_RGB8)
	var noise := FastNoiseLite.new()
	noise.seed = 1627 + kind.length()
	noise.frequency = 0.09
	for y in range(128):
		for x in range(128):
			var n := noise.get_noise_2d(x,y)
			var factor := 0.94 + n * 0.10
			if kind == "tile" and (x < 3 or y < 3):
				factor = 0.40
			if kind == "wood":
				factor += sin(x * 0.6 + n * 3) * 0.08
			if kind == "fabric" or kind == "linen":
				factor += float((x+y)%2) * 0.05
			if kind == "wall" and absf(sin(x * 0.09 + y * 0.04 + n * 0.3)) < 0.014:
				factor *= 0.45
			var pixel := base * factor
			pixel.a = 1.0
			if kind == "stain":
				var radius := Vector2((x-64.0)/64.0,(y-64.0)/64.0).length()
				pixel.a = clampf((0.82-radius+n*0.4)*4,0,1)
			image.set_pixel(x,y,pixel)
			rough.set_pixel(x,y,Color(0.65 + n*0.2,0.65 + n*0.2,0.65 + n*0.2))
			var dx := noise.get_noise_2d(x+1,y)-n
			var dy := noise.get_noise_2d(x,y+1)-n
			normal.set_pixel(x,y,Color(0.5-dx*0.7,0.5-dy*0.7,1))
	if kind!="stain": image.generate_mipmaps()
	rough.generate_mipmaps()
	normal.generate_mipmaps(true)
	var mat := StandardMaterial3D.new()
	mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mat.resource_name = kind.capitalize()
	mat.albedo_texture = ImageTexture.create_from_image(image)
	mat.roughness_texture = ImageTexture.create_from_image(rough)
	mat.normal_enabled = true
	mat.normal_texture = ImageTexture.create_from_image(normal)
	mat.normal_scale = 0.10 if kind == "wall" else 0.07
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3.ONE * (1.0 if kind == "tile" else 0.7)
	mat.metallic = 0.65 if kind == "metal" or kind == "rust" else 0.0
	mat.roughness = 0.65 if kind == "metal" else 0.95
	if kind == "glass":
		mat.metallic = 0.7
		mat.roughness = 0.18
		mat.normal_enabled = false
	if kind == "stain":
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		mat.alpha_scissor_threshold = 0.25
		mat.uv1_triplanar = false
		mat.normal_enabled = false
	if kind == "screen" or kind == "glow":
		mat.emission_enabled = true
		mat.emission = base
		mat.emission_energy_multiplier = 0.8
	cache[kind] = mat
	DirAccess.make_dir_recursive_absolute("res://materials")
	ResourceSaver.save(mat,"res://materials/"+kind+".res",ResourceSaver.FLAG_CHANGE_PATH)
	mat.take_over_path("res://materials/"+kind+".res")
	return mat
