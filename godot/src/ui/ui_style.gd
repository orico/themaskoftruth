class_name UiStyle
extends RefCounted
## The look shared by the game's text: two fonts, their sizes and colours.

const SMALL_SIZE := 14
const BIG_SIZE := 33
const SMALL_COLOUR := Color8(197, 203, 216)

const _SMALL_FONT := "res://assets/fonts/small.ttf"
const _BIG_FONT := "res://assets/fonts/big.ttf"


## A line of small text, centred in the rectangle it is given.
static func small_label(text: String, rect: Rect2) -> Label:
	var label := _label(text, _SMALL_FONT, SMALL_SIZE, SMALL_COLOUR)
	label.position = rect.position
	label.size = rect.size
	return label


## A line of big white text.
static func big_label(text: String) -> Label:
	return style_big(Label.new(), text)


## Gives a label, or a kind of label, the big look.
static func style_big(label: Label, text: String) -> Label:
	return _style(label, text, _BIG_FONT, BIG_SIZE, Color.WHITE)


## A button that is only its words, to sit on a button painted into a picture.
static func text_button(text: String, rect: Rect2) -> Button:
	var button := Button.new()
	button.text = text
	button.flat = true
	button.focus_mode = Control.FOCUS_NONE
	button.position = rect.position
	button.size = rect.size
	use_small_font(button)
	button.add_theme_color_override("font_color", Color.WHITE)
	return button


static func use_small_font(control: Control) -> void:
	control.add_theme_font_override("font", load(_SMALL_FONT))
	control.add_theme_font_size_override("font_size", SMALL_SIZE)


## A picture placed in the middle of the stage, at its own size.
static func centred_picture(picture: StringName) -> TextureRect:
	var shown := TextureRect.new()
	shown.texture = Pictures.texture(picture)
	shown.position = ((Layout.STAGE_SIZE - shown.texture.get_size()) / 2.0).floor()
	shown.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return shown


static func _label(text: String, font: String, font_size: int, colour: Color) -> Label:
	return _style(Label.new(), text, font, font_size, colour)


static func _style(label: Label, text: String, font: String, font_size: int, colour: Color) -> Label:
	label.text = text
	label.add_theme_font_override("font", load(font))
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", colour)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label
