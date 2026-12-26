## Copyright (C) 2026 Arteon
## SPDX-License-Identifier: MIT

## -*- texinfo -*-
## @deftypefn  {} {[@var{normal}, @var{large}] =} contrast_level (@var{text}, @var{background})
## Return the WCAG level that two colors reach, as @qcode{"AAA"},
## @qcode{"AA"} or @qcode{"fail"}.
##
## @var{normal} is for regular text, which needs 4.5:1 for AA and 7:1 for
## AAA.  @var{large} is for large text (at least 24 px, or 18.66 px in bold),
## which needs 3:1 for AA and 4.5:1 for AAA.  Without output arguments the
## function prints the ratio and both levels.
##
## @example
## contrast_level ("#ffffff", "#1d4ed8")
##   @print{} 6.70:1
##   @print{} Normal text: AA
##   @print{} Large text: AAA
## @end example
## @seealso{contrast_ratio}
## @end deftypefn

function [normal, large] = contrast_level (text, background)
  if (nargin != 2)
    print_usage ();
  endif
  ratio = contrast_ratio (text, background);
  n = level (ratio, 4.5, 7);
  l = level (ratio, 3, 4.5);
  if (nargout == 0)
    ## Cut to two decimals: rounding up could show 4.50 for a failing pair.
    printf ("%.2f:1\nNormal text: %s\nLarge text: %s\n",
            floor (ratio * 100 + 1e-4) / 100, n, l);
  else
    normal = n;
    large = l;
  endif
endfunction

function name = level (ratio, aa, aaa)
  if (ratio >= aaa)
    name = "AAA";
  elseif (ratio >= aa)
    name = "AA";
  else
    name = "fail";
  endif
endfunction

%!test
%! [n, l] = contrast_level ("#ffffff", "#1d4ed8");
%! assert (n, "AA");
%! assert (l, "AAA");
%!test
%! [n, l] = contrast_level ("#777777", "#ffffff");
%! assert (n, "fail");
%! assert (l, "AA");
%!test
%! [n, l] = contrast_level ("#fff", "#fff");
%! assert ({n, l}, {"fail", "fail"});
%!test
%! [n, l] = contrast_level ("000", "fff");
%! assert ({n, l}, {"AAA", "AAA"});
%!test
%! out = evalc ('contrast_level ("#ffffff", "#1d4ed8")');
%! assert (out, sprintf ("6.70:1\nNormal text: AA\nLarge text: AAA\n"));
%!error <TEXT> contrast_level ("zzz", "#fff")
