## Copyright (C) 2026 Arteon
## SPDX-License-Identifier: MIT

## -*- texinfo -*-
## @deftypefn  {} {@var{ratio} =} contrast_ratio (@var{text}, @var{background})
## Return the WCAG 2 contrast ratio of two colors, a number from 1 to 21.
##
## Write a color as @qcode{"#1d4ed8"}, @qcode{"1d4ed8"}, the short form
## @qcode{"fff"} or a vector @code{[R G B]} with integers from 0 to 255.
## The order of the colors does not change the result.
##
## @example
## contrast_ratio ("#767676", "#ffffff")
##   @result{} 4.5422
## @end example
##
## The same calculation with a preview is at
## @url{https://arteontools.com/colours/palettes-contrast/color-contrast-checker}.
## @seealso{contrast_level}
## @end deftypefn

function ratio = contrast_ratio (text, background)
  if (nargin != 2)
    print_usage ();
  endif
  a = relative_luminance (dc_color (text, "TEXT")) + 0.05;
  b = relative_luminance (dc_color (background, "BACKGROUND")) + 0.05;
  ratio = max (a, b) / min (a, b);
endfunction

function y = relative_luminance (rgb)
  c = rgb / 255;
  low = c <= 0.04045;
  c(low) = c(low) / 12.92;
  c(! low) = ((c(! low) + 0.055) / 1.055) .^ 2.4;
  y = [0.2126 0.7152 0.0722] * c(:);
endfunction

%!assert (contrast_ratio ("#000000", "#ffffff"), 21, 1e-12)
%!assert (contrast_ratio ("fff", "#FFFFFF"), 1, 1e-12)
%!assert (floor (contrast_ratio ("#767676", "#ffffff") * 100) / 100, 4.54)
%!assert (floor (contrast_ratio ("#ffffff", "#1d4ed8") * 100) / 100, 6.70)
%!assert (contrast_ratio ([0 0 0], "fff"), contrast_ratio ("fff", [0 0 0]), 1e-12)
%!assert (contrast_ratio (" #abc ", "aabbcc"), 1, 1e-12)
%!error <TEXT> contrast_ratio ("#12345", "#fff")
%!error <TEXT> contrast_ratio ("red", "#fff")
%!error <BACKGROUND> contrast_ratio ("#fff", [256 0 0])
%!error <BACKGROUND> contrast_ratio ("#fff", [1.5 0 0])
%!error <BACKGROUND> contrast_ratio ("#fff", {"#000"})
%!error <TEXT> contrast_ratio (123, "#fff")
%!error <TEXT> contrast_ratio ("", "#fff")
%!error contrast_ratio ("#fff")
