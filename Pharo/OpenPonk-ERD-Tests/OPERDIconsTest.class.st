"
Verifies that ERD icon getters inherit theme-aware caching and dark-theme monochrome adaptation from OPIcons while preserving dimensions and alpha transparency.
"
Class {
	#name : 'OPERDIconsTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-ERD-Tests-Icons',
	#package : 'OpenPonk-ERD-Tests',
	#tag : 'Icons'
}

{ #category : 'helpers' }
OPERDIconsTest >> allExpectedIconSelectors [

	^ self standardIconSelectors , self paletteIconSelectors
]

{ #category : 'helpers' }
OPERDIconsTest >> alphaValuesOf: aForm [

	| form32 width height values |
	form32 := aForm asFormOfDepth: 32.
	form32 unhibernate.
	width := form32 width.
	height := form32 height.
	values := ByteArray new: width * height.
	1 to: values size do: [ :index | values at: index put: ((form32 bits at: index) bitShift: -24) ].
	^ values
]

{ #category : 'helpers' }
OPERDIconsTest >> averageOpaqueLuminanceOf: aForm [

	| form32 bits opaqueCount luminanceSum |
	form32 := aForm asFormOfDepth: 32.
	form32 unhibernate.
	bits := form32 bits.
	opaqueCount := 0.
	luminanceSum := 0.0.
	1 to: bits size do: [ :index |
			| pixel alpha |
			pixel := bits at: index.
			alpha := pixel bitShift: -24.
			alpha > 16 ifTrue: [
					| red green blue |
					red := ((pixel bitShift: -16) bitAnd: 255) / 255.0.
					green := ((pixel bitShift: -8) bitAnd: 255) / 255.0.
					blue := (pixel bitAnd: 255) / 255.0.
					opaqueCount := opaqueCount + 1.
					luminanceSum := luminanceSum + (Color r: red g: green b: blue) luminance ] ].
	opaqueCount = 0 ifTrue: [ ^ 0.0 ].
	^ luminanceSum / opaqueCount
]

{ #category : 'helpers' }
OPERDIconsTest >> paletteIconSelectors [

	^ #( #opErdAttributePaletteIcon #opErdDerivedAttributePaletteIcon #opErdEntityPaletteIcon #opErdIdentifyingRelationPaletteIcon
	     #opErdKeyAttributePaletteIcon #opErdMultivaluedAttributePaletteIcon #opErdRelationPaletteIcon #opErdWeakEntityPaletteIcon )
]

{ #category : 'helpers' }
OPERDIconsTest >> standardIconSelectors [

	^ #( #opErdAttributeIcon #opErdConnectionIcon #opErdCustomStateIcon #opErdDerivedAttributeIcon #opErdDiagramIcon
	     #opErdDisjointExtensionIcon #opErdEntityIcon #opErdIdentifyingRelationIcon #opErdInheritanceConnectionIcon
	     #opErdKeyAttributeIcon #opErdMultivaluedAttributeIcon #opErdOverlappingExtensionIcon #opErdRelationIcon #opErdTotalConnectionIcon
	     #opErdUnionExtensionIcon #opErdWeakEntityIcon )
]

{ #category : 'running' }
OPERDIconsTest >> tearDown [

	OPIcons resetIcons.
	super tearDown
]

{ #category : 'tests' }
OPERDIconsTest >> testAllIconsCachePerThemeAndAdaptInDarkThemes [

	| iconSelectors lightForms formMapping |
	iconSelectors := self allExpectedIconSelectors.
	formMapping := ScalingCanvas classPool at: #FormMapping.
	lightForms := Dictionary new.
	OPIconThemeAdapter useUITheme: PharoLightTheme new during: [
			OPIcons resetIcons.
			iconSelectors do: [ :selector |
					| firstForm secondForm formSet form2x |
					firstForm := OPERDIcons perform: selector.
					secondForm := OPERDIcons perform: selector.
					formSet := OPERDIcons formSetAt: selector ifAbsent: [ nil ].
					self assert: firstForm isForm description: (String streamContents: [ :stream |
								 stream nextPutAll: 'OPERDIcons>>#'.
								 stream nextPutAll: selector asString.
								 stream nextPutAll: ' must return a Form' ]).
					self assert: secondForm identicalTo: firstForm.
					self assert: formSet isNotNil description: 'Cached FormSet must exist for every ERD icon'.
					form2x := formSet forms detect: [ :each | each extent = (firstForm extent * 2) ] ifNone: [ nil ].
					self assert: form2x isNotNil description: 'Cached FormSet must contain a 2x Form'.
					self assert: (formMapping at: firstForm ifAbsent: [ nil ]) identicalTo: form2x.
					lightForms at: selector put: firstForm ] ].

	{
		PharoDarkTheme new.
		DarkBlueTheme new } do: [ :darkTheme |
			OPIconThemeAdapter useUITheme: darkTheme during: [
					iconSelectors do: [ :selector |
							| lightForm darkForm cachedDarkForm formSet darkForm2x lightAlphas darkAlphas |
							lightForm := lightForms at: selector.
							darkForm := OPERDIcons perform: selector.
							cachedDarkForm := OPERDIcons perform: selector.
							formSet := OPERDIcons formSetAt: selector ifAbsent: [ nil ].
							darkForm2x := formSet forms detect: [ :each | each extent = (darkForm extent * 2) ] ifNone: [ nil ].
							self assert: cachedDarkForm identicalTo: darkForm.
							self assert: darkForm extent equals: lightForm extent.
							self assert: darkForm2x isNotNil description: 'Dark cached FormSet must contain a 2x Form'.
							self assert: (formMapping at: darkForm ifAbsent: [ nil ]) identicalTo: darkForm2x.
							lightAlphas := self alphaValuesOf: lightForm.
							darkAlphas := self alphaValuesOf: darkForm.
							1 to: lightAlphas size do: [ :index |
							(lightAlphas at: index) = 0 ifTrue: [ self assert: (darkAlphas at: index) equals: 0 ] ].
							self assert: (self averageOpaqueLuminanceOf: darkForm) > 0.65 description: (String streamContents: [ :stream |
										 stream nextPutAll: 'Dark-adapted 1x OPERDIcons>>#'.
										 stream nextPutAll: selector asString.
										 stream nextPutAll: ' must achieve luminance above 0.65' ]).
							self assert: (self averageOpaqueLuminanceOf: darkForm2x) > 0.65 description: (String streamContents: [ :stream |
										 stream nextPutAll: 'Dark-adapted 2x OPERDIcons>>#'.
										 stream nextPutAll: selector asString.
										 stream nextPutAll: ' must achieve luminance above 0.65' ]) ] ] ]
]

{ #category : 'tests' }
OPERDIconsTest >> testAllIconsHaveNoOpaqueLightGrayMattePixels [

	OPIconThemeAdapter useUITheme: PharoLightTheme new during: [
			OPIcons resetIcons.
			self allExpectedIconSelectors do: [ :selector |
					| formSet |
					OPERDIcons perform: selector.
					formSet := OPERDIcons formSetAt: selector ifAbsent: [ nil ].
					formSet forms do: [ :eachForm |
							| form32 bits opaqueLightCount |
							form32 := (eachForm asFormOfDepth: 32) deepCopy.
							form32 unhibernate.
							bits := form32 bits.
							opaqueLightCount := 0.
							1 to: bits size do: [ :index |
									| pixel alpha luminance |
									pixel := bits at: index.
									alpha := pixel bitShift: -24.
									alpha >= 220 ifTrue: [
											luminance := ((pixel bitShift: -16) bitAnd: 255) * 0.299 + (((pixel bitShift: -8) bitAnd: 255) * 0.587)
											             + ((pixel bitAnd: 255) * 0.114) / 255.0.
											luminance > 0.55 ifTrue: [ opaqueLightCount := opaqueLightCount + 1 ] ] ].
							self assert: opaqueLightCount equals: 0 ] ] ]
]

{ #category : 'tests' }
OPERDIconsTest >> testDiagramIconHasStandard16x16Extent [

	self assert: OPERDIcons opErdDiagramIcon extent equals: 16 @ 16
]

{ #category : 'tests' }
OPERDIconsTest >> testInheritsFromOPIconsAndResolvesThroughIconProvider [

	| expectedSelectors provider |
	expectedSelectors := self allExpectedIconSelectors.
	self assert: OPERDIcons superclass identicalTo: OPIcons.
	self assertCollection: OPERDIcons iconSelectors hasSameElements: expectedSelectors.
	provider := OPIconProvider new.
	OPIconThemeAdapter useUITheme: PharoDarkTheme new during: [
			| resolvedIcon |
			resolvedIcon := provider iconNamed: #opErdEntityIcon ifAbsent: [ nil ].
			self assert: resolvedIcon isForm description: 'OPIconProvider must resolve OPERDIcons selectors'.
			self assert: resolvedIcon identicalTo: OPERDIcons opErdEntityIcon ]
]

{ #category : 'tests' }
OPERDIconsTest >> testPaletteIconsHave32x16And64x32FormSets [

	OPIconThemeAdapter useUITheme: PharoLightTheme new during: [
			OPIcons resetIcons.
			self paletteIconSelectors do: [ :selector |
					| form1x formSet |
					form1x := OPERDIcons perform: selector.
					formSet := OPERDIcons formSetAt: selector ifAbsent: [ nil ].
					self assert: form1x extent equals: 32 @ 16.
					self assertCollection: (formSet forms collect: #extent) hasSameElements: {
							(32 @ 16).
							(64 @ 32) } ] ]
]

{ #category : 'tests' }
OPERDIconsTest >> testStandardIconsHave16x16And32x32FormSets [

	OPIconThemeAdapter useUITheme: PharoLightTheme new during: [
			OPIcons resetIcons.
			self standardIconSelectors do: [ :selector |
					| form1x formSet |
					form1x := OPERDIcons perform: selector.
					formSet := OPERDIcons formSetAt: selector ifAbsent: [ nil ].
					self assert: form1x extent equals: 16 @ 16.
					self assertCollection: (formSet forms collect: #extent) hasSameElements: {
							(16 @ 16).
							(32 @ 32) } ] ]
]
