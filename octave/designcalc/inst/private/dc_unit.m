## Copyright (C) 2026 Arteon
## SPDX-License-Identifier: MIT

## -*- texinfo -*-
## @deftypefn {} {@var{mm} =} dc_unit (@var{unit})
## Length of one mm, cm, in or pt in millimeters.  Private helper.
## @end deftypefn

function mm = dc_unit (unit)
  if (! (ischar (unit) && isrow (unit)))
    unit = "";
  endif
  switch (lower (strtrim (unit)))
    case "mm"
      mm = 1;
    case "cm"
      mm = 10;
    case {"in", "inch"}
      mm = 25.4;
    case "pt"
      mm = 25.4 / 72;
    otherwise
      error ("designcalc:unit", "UNIT must be \"mm\", \"cm\", \"in\" or \"pt\".");
  endswitch
endfunction
