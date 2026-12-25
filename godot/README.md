# Contrast Check for Godot

An editor addon that finds text which is hard to read. It measures every label, button and text field in the open scene against the color behind it and compares the result with WCAG, the accessibility standard for contrast. It works in Godot 4.4 and newer.

## Installation

1. Copy the `addons/contrast_check` folder to the `addons` folder of your project.
2. Open **Project > Project Settings > Plugins** and enable **Contrast Check**.

The **Contrast** dock appears below the Inspector.

## Use

- **Check open scene** lists the texts with their contrast. Select a row to select the node.
- **Strict level (AAA)** asks for 7:1 instead of 4.5:1. Text of 24 px and more needs 4.5:1 instead of 3:1.
- **Show only problems** hides the texts that pass.
- **Text color** and **Background color** compare any two colors. The text color can be translucent.

The background of a text is the last solid color drawn before it that covers the whole text: a `ColorRect`, a panel, or the style of the control itself. Without one, the addon takes the default clear color of the project. A text over a picture or a gradient has no single background color, so the addon marks it with "by eye". Colors changed by shaders, lights or scripts at run time are not measured.

## Use in your own scripts

```gdscript
const Contrast := preload("res://addons/contrast_check/contrast.gd")

func _ready() -> void:
	print(Contrast.ratio(Color.WHITE, Color("1d4ed8"))) # about 6.7
```

## Tests

```
godot --headless --path . --script res://test/run.gd
```

## Links

- [ArteonTools](https://arteontools.com)
- [Source code](https://github.com/OskarWiktor/arteontools/tree/main/godot)

License: MIT
