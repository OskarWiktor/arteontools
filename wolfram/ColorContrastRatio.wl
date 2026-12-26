ColorContrastRatio[text_?ColorQ, background_?ColorQ] := Module[{back, front},
  back = blendOver[background, {1, 1, 1}];
  front = blendOver[text, back];
  luminanceRatio[relativeLuminance[front], relativeLuminance[back]]]

ColorContrastRatio[text_?ColorQ, background_?ColorQ, "Levels"] := With[{ratio = ColorContrastRatio[text, background]},
  <|"AA" -> ratio >= 4.5, "AAA" -> ratio >= 7, "AALargeText" -> ratio >= 3, "AAALargeText" -> ratio >= 4.5|>]

ColorContrastRatio[background_?ColorQ][text_?ColorQ] := ColorContrastRatio[text, background]

blendOver[color_, back_] := With[{rgba = PadRight[N[List @@ ColorConvert[color, "RGB"]], 4, 1]},
  Clip[Last[rgba] Most[rgba] + (1 - Last[rgba]) back, {0, 1}]]

linearChannel[value_] := If[value <= 0.04045, value/12.92, ((value + 0.055)/1.055)^2.4]

relativeLuminance[rgb_] := {0.2126, 0.7152, 0.0722} . Map[linearChannel, rgb]

luminanceRatio[first_, second_] := (Max[first, second] + 0.05)/(Min[first, second] + 0.05)
