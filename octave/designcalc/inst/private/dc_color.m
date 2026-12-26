## Copyright (C) 2026 Arteon
## SPDX-License-Identifier: MIT

## -*- texinfo -*-
## @deftypefn {} {@var{rgb} =} dc_color (@var{value}, @var{name})
## Read a color written as "#1d4ed8", "1d4ed8", "fff" or as a vector of
## three integers from 0 to 255.  Private helper of designcalc.
## @end deftypefn

function rgb = dc_color (value, name)
  if (ischar (value) && isrow (value))
    hex = strtrim (value);
    if (! isempty (hex) && hex(1) == "#")
      hex = hex(2:end);
    endif
    if (! all (isxdigit (hex)) || ! any (numel (hex) == [3 6]))
      error ("designcalc:color",
             "%s: \"%s\" is not a color. Write it like #1d4ed8 or fff.",
             name, value);
    endif
    if (numel (hex) == 3)
      hex = hex([1 1 2 2 3 3]);
    endif
    rgb = hex2dec ({hex(1:2), hex(3:4), hex(5:6)}).';
  elseif (isnumeric (value) && isreal (value) && numel (value) == 3
          && all (isfinite (value(:))) && all (value(:) >= 0)
          && all (value(:) <= 255) && all (value(:) == fix (value(:))))
    rgb = double (value(:).');
  else
    error ("designcalc:color",
           "%s must be a hex color like \"#1d4ed8\" or a vector [R G B] with integers from 0 to 255.",
           name);
  endif
endfunction
