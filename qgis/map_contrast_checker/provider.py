import os

from qgis.core import QgsProcessingProvider
from qgis.PyQt.QtGui import QIcon

from .algorithms import ColorContrastAlgorithm, LabelContrastAlgorithm


class ContrastProvider(QgsProcessingProvider):
    def loadAlgorithms(self):
        self.addAlgorithm(ColorContrastAlgorithm())
        self.addAlgorithm(LabelContrastAlgorithm())

    def id(self):
        return "mapcontrast"

    def name(self):
        return "Map contrast"

    def icon(self):
        return QIcon(os.path.join(os.path.dirname(__file__), "icon.png"))
