from qgis.core import (
    QgsProcessing,
    QgsProcessingAlgorithm,
    QgsProcessingException,
    QgsProcessingOutputNumber,
    QgsProcessingOutputString,
    QgsProcessingParameterColor,
    QgsProcessingParameterVectorLayer,
    QgsUnitTypes,
)
from qgis.PyQt.QtGui import QColor

from . import contrast

HELP_URL = "https://arteontools.com/colours/palettes-contrast/color-contrast-checker"


def _rgb(color):
    return (color.red(), color.green(), color.blue())


class ColorContrastAlgorithm(QgsProcessingAlgorithm):
    TEXT = "TEXT"
    BACKGROUND = "BACKGROUND"
    RATIO = "RATIO"
    NORMAL = "NORMAL_TEXT"
    LARGE = "LARGE_TEXT"

    def createInstance(self):
        return ColorContrastAlgorithm()

    def name(self):
        return "colorcontrast"

    def displayName(self):
        return "Contrast between two colors"

    def shortHelpString(self):
        return (
            "Calculates the WCAG 2 contrast ratio between a text color and a background "
            "color, from 1:1 to 21:1, and the level it reaches. Normal text needs 4.5:1 for "
            "AA and 7:1 for AAA. Large text, 18 pt or 14 pt bold, needs 3:1 and 4.5:1."
        )

    def helpUrl(self):
        return HELP_URL

    def initAlgorithm(self, config=None):
        self.addParameter(QgsProcessingParameterColor(self.TEXT, "Text color", QColor(0, 0, 0), False))
        self.addParameter(
            QgsProcessingParameterColor(self.BACKGROUND, "Background color", QColor(255, 255, 255), False)
        )
        self.addOutput(QgsProcessingOutputNumber(self.RATIO, "Contrast ratio"))
        self.addOutput(QgsProcessingOutputString(self.NORMAL, "Level for normal text"))
        self.addOutput(QgsProcessingOutputString(self.LARGE, "Level for large text"))

    def processAlgorithm(self, parameters, context, feedback):
        text = self.parameterAsColor(parameters, self.TEXT, context)
        background = self.parameterAsColor(parameters, self.BACKGROUND, context)
        if not text.isValid() or not background.isValid():
            raise QgsProcessingException("Both colors are needed.")
        value = contrast.ratio(_rgb(text), _rgb(background))
        normal = contrast.level(value)
        large = contrast.level(value, large_text=True)
        feedback.pushInfo(
            "{} on {}: {}, normal text {}, large text {}".format(
                text.name(), background.name(), contrast.format_ratio(value), normal, large
            )
        )
        return {self.RATIO: round(value, 4), self.NORMAL: normal, self.LARGE: large}


class LabelContrastAlgorithm(QgsProcessingAlgorithm):
    INPUT = "INPUT"
    BACKGROUND = "BACKGROUND"
    LOWEST = "LOWEST_RATIO"
    CHECKED = "CHECKED_STYLES"
    FAILING = "FAILING_STYLES"

    def createInstance(self):
        return LabelContrastAlgorithm()

    def name(self):
        return "labelcontrast"

    def displayName(self):
        return "Check label contrast of a layer"

    def shortHelpString(self):
        return (
            "Checks whether the labels of a vector layer are readable. Each label style is "
            "compared with its buffer, or with its background shape, or, when it has neither, "
            "with the map background color you choose. Opacity is taken into account. Rule-based "
            "labels are checked rule by rule. The log lists every style with its contrast and "
            "WCAG level. Text of 18 pt or 14 pt bold counts as large text."
        )

    def helpUrl(self):
        return HELP_URL

    def initAlgorithm(self, config=None):
        self.addParameter(
            QgsProcessingParameterVectorLayer(
                self.INPUT, "Layer with labels", [QgsProcessing.TypeVectorAnyGeometry]
            )
        )
        self.addParameter(
            QgsProcessingParameterColor(
                self.BACKGROUND, "Map background under the labels", QColor(255, 255, 255), False
            )
        )
        self.addOutput(QgsProcessingOutputNumber(self.LOWEST, "Lowest contrast ratio"))
        self.addOutput(QgsProcessingOutputNumber(self.CHECKED, "Label styles checked"))
        self.addOutput(QgsProcessingOutputNumber(self.FAILING, "Label styles below WCAG AA"))

    @staticmethod
    def _styles(layer):
        labeling = layer.labeling()
        if labeling is None or not layer.labelsEnabled():
            return []
        if labeling.type() == "simple":
            return [("Labels", labeling.settings())]
        styles = []
        if labeling.type() == "rule-based":
            for rule in labeling.rootRule().descendants():
                if rule.active() and rule.settings() is not None:
                    styles.append((rule.description() or rule.filterExpression() or "Rule", rule.settings()))
        return styles

    @staticmethod
    def _is_large(text_format):
        if text_format.sizeUnit() != QgsUnitTypes.RenderPoints:
            return False
        bold = text_format.font().bold() or text_format.forcedBold()
        return text_format.size() >= 18 or (bold and text_format.size() >= 14)

    def processAlgorithm(self, parameters, context, feedback):
        layer = self.parameterAsVectorLayer(parameters, self.INPUT, context)
        if layer is None:
            raise QgsProcessingException("Choose a vector layer.")
        map_background = self.parameterAsColor(parameters, self.BACKGROUND, context)
        if not map_background.isValid():
            raise QgsProcessingException("Choose the map background color.")
        styles = self._styles(layer)
        if not styles:
            raise QgsProcessingException(
                "The layer {} has no labels turned on, so there is nothing to check.".format(layer.name())
            )

        lowest = None
        failing = 0
        for title, settings in styles:
            fmt = settings.format()
            under = _rgb(map_background)
            against = "map background"
            shape = fmt.background()
            if shape.enabled():
                under = contrast.blend(_rgb(shape.fillColor()), shape.fillColor().alphaF() * shape.opacity(), under)
                against = "background shape"
            buffer = fmt.buffer()
            if buffer.enabled():
                under = contrast.blend(_rgb(buffer.color()), buffer.color().alphaF() * buffer.opacity(), under)
                against = "buffer"
            text = contrast.blend(_rgb(fmt.color()), fmt.color().alphaF() * fmt.opacity(), under)
            value = contrast.ratio(text, under)
            large = self._is_large(fmt)
            result = contrast.level(value, large_text=large)
            if result == "fail":
                failing += 1
            lowest = value if lowest is None else min(lowest, value)
            feedback.pushInfo(
                "{}: {} against the {}, {} for {} text".format(
                    title, contrast.format_ratio(value), against, result, "large" if large else "normal"
                )
            )

        return {self.LOWEST: round(lowest, 4), self.CHECKED: len(styles), self.FAILING: failing}
