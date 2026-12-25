"""Checks the installed extension inside a running LibreOffice.

Usage: python3 check_in_calc.py <port> <file to save, optional>
Start LibreOffice first: soffice --headless --accept="socket,port=<port>;urp;"
"""

import sys

import uno
from com.sun.star.beans import PropertyValue

CASES = [
    # formula, expected value, None means an error in the cell
    ("=PXTOREM(24)", 1.5),
    ("=PXTOREM(24;10)", 2.4),
    ("=PXTOREM(-8)", -0.5),
    ("=PXTOREM(0)", 0),
    ("=PXTOREM(24;0)", None),
    ("=PXTOREM(24;-16)", None),
    ("=PXTOREM(\"abc\")", None),
    ("=PXTOREM(24;\"abc\")", None),
    ("=PXTOREM()", None),
    ("=REMTOPX(1.5)", 24),
    ("=REMTOPX(1.5;20)", 30),
    ("=REMTOPX(PXTOREM(37))", 37),
    ("=PXTOLENGTH(300;\"mm\";300)", 25.4),
    ("=PXTOLENGTH(96;\"in\")", 1),
    ("=PXTOLENGTH(96;\" CM \")", 2.54),
    ("=PXTOLENGTH(96;\"pt\")", 72),
    ("=PXTOLENGTH(96;\"pc\")", 6),
    ("=PXTOLENGTH(1152;\"ft\")", 1),
    ("=PXTOLENGTH(96;\"m\")", 0.0254),
    ("=PXTOLENGTH(96;\"yd\")", None),
    ("=PXTOLENGTH(96;\"\")", None),
    ("=PXTOLENGTH(96;\"mm\";0)", None),
    ("=LENGTHTOPX(210;\"mm\";300)", 210 / 25.4 * 300),
    ("=LENGTHTOPX(1;\"in\";300)", 300),
    ("=LENGTHTOPX(72;\"pt\")", 96),
    ("=CONTRASTRATIO(\"#000000\";\"#FFFFFF\")", 21),
    ("=CONTRASTRATIO(\"fff\";\"#000\")", 21),
    ("=CONTRASTRATIO(\" #767676 \";\"#ffffff\")", 4.5422),
    ("=CONTRASTRATIO(\"#777777\";\"#ffffff\")", 4.4781),
    ("=CONTRASTRATIO(\"#ABC\";\"#aabbcc\")", 1),
    ("=CONTRASTRATIO(\"red\";\"#ffffff\")", None),
    ("=CONTRASTRATIO(\"#12345\";\"#ffffff\")", None),
    ("=CONTRASTRATIO(\"#ffffff00\";\"#ffffff\")", None),
    ("=CONTRASTRATIO(111;\"#ffffff\")", None),
    ("=CONTRASTRATIO(1.5;\"#ffffff\")", None),
    ("=CONTRASTLEVEL(\"#000000\";\"#FFFFFF\")", "AAA"),
    ("=CONTRASTLEVEL(\"#767676\";\"#FFFFFF\")", "AA"),
    ("=CONTRASTLEVEL(\"#777777\";\"#FFFFFF\")", "AA Large"),
    ("=CONTRASTLEVEL(\"#CCCCCC\";\"#FFFFFF\")", "Fail"),
    # Cells: C1 holds 333333 as a number, C2 #FFFFFF as text, C3 is empty, C4 a 6-digit code with a leading zero
    ("=CONTRASTRATIO(C1;C2)", 12.6347),
    ("=CONTRASTRATIO(C4;C2)", 19.0342),
    ("=CONTRASTRATIO(C3;C2)", None),
    ("=PXTOREM(C5;C3)", None),
    ("=PXTOREM(C3)", 0),
    ("=PXTOLENGTH(C5;\"in\")", 0.25),
    ("=CONTRASTLEVEL(C3;C3)", None),
]


def main():
    local = uno.getComponentContext()
    resolver = local.ServiceManager.createInstanceWithContext(
        "com.sun.star.bridge.UnoUrlResolver", local
    )
    context = resolver.resolve(
        f"uno:socket,host=localhost,port={sys.argv[1]};urp;StarOffice.ComponentContext"
    )
    desktop = context.ServiceManager.createInstanceWithContext("com.sun.star.frame.Desktop", context)
    hidden = PropertyValue()
    hidden.Name, hidden.Value = "Hidden", True
    document = desktop.loadComponentFromURL("private:factory/scalc", "_blank", 0, (hidden,))
    sheet = document.Sheets.getByIndex(0)
    sheet.getCellRangeByName("C1").setFormula("333333")
    sheet.getCellRangeByName("C2").String = "#FFFFFF"
    sheet.getCellRangeByName("C4").setFormula("001122")
    sheet.getCellRangeByName("C5").Value = 24
    failed = 0
    for row, (formula, expected) in enumerate(CASES):
        cell = sheet.getCellByPosition(0, row)
        cell.setFormula(formula)
        if expected is None:
            passed = cell.getError() != 0
        elif isinstance(expected, str):
            passed = cell.getError() == 0 and cell.String == expected
        else:
            passed = cell.getError() == 0 and abs(cell.Value - expected) < 0.0001
        failed += not passed
        print("ok  " if passed else "FAIL", formula, cell.String, cell.getError())
    print(f"{len(CASES) - failed} of {len(CASES)} passed")
    if len(sys.argv) > 2:
        document.storeToURL(uno.systemPathToFileUrl(sys.argv[2]), ())
    document.close(True)
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
