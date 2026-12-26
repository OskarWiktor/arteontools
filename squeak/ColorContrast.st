"ColorContrast 1.0.0 for Squeak. MIT License.
Contrast between two colors according to WCAG 2.
https://arteontools.com/colours/palettes-contrast/color-contrast-checker"!

!Color methodsFor: '*ColorContrast' stamp: 'at 12/26/2026 08:00'!
relativeLuminance
	"Answer the WCAG 2 relative luminance, from 0 for black to 1 for white."

	| linear |
	linear := [:channel | channel <= 0.04045
		ifTrue: [channel / 12.92]
		ifFalse: [((channel + 0.055) / 1.055) raisedTo: 2.4]].
	^ (0.2126 * (linear value: self red))
		+ (0.7152 * (linear value: self green))
		+ (0.0722 * (linear value: self blue))! !

!Color methodsFor: '*ColorContrast' stamp: 'at 12/26/2026 08:00'!
contrastRatioWith: aColor
	"Answer the WCAG 2 contrast, from 1 to 21. The order of the colors does not matter. Transparency is ignored."

	| mine other |
	mine := self relativeLuminance.
	other := aColor relativeLuminance.
	^ ((mine max: other) + 0.05) / ((mine min: other) + 0.05)! !

!Color methodsFor: '*ColorContrast' stamp: 'at 12/26/2026 08:00'!
readableTextColor
	"Answer black or white, whichever is easier to read on me."

	^ (self contrastRatioWith: Color white) > (self contrastRatioWith: Color black)
		ifTrue: [Color white]
		ifFalse: [Color black]! !

!Color methodsFor: '*ColorContrast' stamp: 'at 12/26/2026 08:00'!
isReadableOn: aColor
	"Answer whether normal text in my color meets WCAG level AA on aColor."

	^ (self contrastRatioWith: aColor) >= 4.5! !

!Color methodsFor: '*ColorContrast' stamp: 'at 12/26/2026 08:00'!
isReadableAsLargeTextOn: aColor
	"Answer whether large text in my color meets WCAG level AA on aColor."

	^ (self contrastRatioWith: aColor) >= 3! !


TestCase subclass: #ColorContrastTest
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ColorContrast-Tests'!

!ColorContrastTest methodsFor: 'tests' stamp: 'at 12/26/2026 08:00'!
testBlackAndWhite

	self assert: ((Color black contrastRatioWith: Color white) closeTo: 21).
	self assert: ((Color white contrastRatioWith: Color black) closeTo: 21).
	self assert: ((Color red contrastRatioWith: Color red) closeTo: 1)! !

!ColorContrastTest methodsFor: 'tests' stamp: 'at 12/26/2026 08:00'!
testKnownRatios

	#(('#767676' 4.54) ('#777777' 4.48) ('#0000FF' 8.59) ('#FF0000' 4.0)) do: [:pair |
		| ratio |
		ratio := (Color fromString: pair first) contrastRatioWith: Color white.
		self assert: (ratio - pair second) abs < 0.01]! !

!ColorContrastTest methodsFor: 'tests' stamp: 'at 12/26/2026 08:00'!
testReadableTextColor

	self assert: Color blue readableTextColor = Color white.
	self assert: Color yellow readableTextColor = Color black! !

!ColorContrastTest methodsFor: 'tests' stamp: 'at 12/26/2026 08:00'!
testLevelAA

	| gray |
	gray := Color fromString: '#777777'.
	self deny: (gray isReadableOn: Color white).
	self assert: (gray isReadableAsLargeTextOn: Color white).
	self assert: (Color black isReadableOn: Color white)! !
