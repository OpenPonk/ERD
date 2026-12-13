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

{ #category : 'running' }
OPERDIconsTest >> tearDown [

	OPIcons resetIcons.
	super tearDown
]

{ #category : 'tests' }
OPERDIconsTest >> testAllIconsCachePerThemeAndAdaptInDarkThemes [

	| iconSelectors lightForms |
	iconSelectors := #( #opErdAttributeIcon #opErdConnectionIcon #opErdCustomStateIcon #opErdDerivedAttributeIcon
	                    #opErdDiagramIcon #opErdDisjointExtensionIcon #opErdEntityIcon #opErdIdentifyingRelationIcon
	                    #opErdInheritanceConnectionIcon #opErdKeyAttributeIcon #opErdMultivaluedAttributeIcon
	                    #opErdOverlappingExtensionIcon #opErdRelationIcon #opErdTotalConnectionIcon #opErdUnionExtensionIcon
	                    #opErdWeakEntityIcon ).
	lightForms := Dictionary new.
	OPIconThemeAdapter useUITheme: PharoLightTheme new during: [
			OPIcons resetIcons.
			iconSelectors do: [ :selector |
					| firstForm secondForm |
					firstForm := OPERDIcons perform: selector.
					secondForm := OPERDIcons perform: selector.
					self assert: firstForm isForm description: (String streamContents: [ :stream |
								 stream nextPutAll: 'OPERDIcons>>#'.
								 stream nextPutAll: selector asString.
								 stream nextPutAll: ' must return a Form' ]).
					self assert: secondForm identicalTo: firstForm.
					lightForms at: selector put: firstForm ] ].

	{
		PharoDarkTheme new.
		DarkBlueTheme new } do: [ :darkTheme |
			OPIconThemeAdapter useUITheme: darkTheme during: [
					iconSelectors do: [ :selector |
							| lightForm darkForm cachedDarkForm lightAlphas darkAlphas |
							lightForm := lightForms at: selector.
							darkForm := OPERDIcons perform: selector.
							cachedDarkForm := OPERDIcons perform: selector.
							self assert: cachedDarkForm identicalTo: darkForm.
							self assert: darkForm extent equals: lightForm extent.
							lightAlphas := self alphaValuesOf: lightForm.
							darkAlphas := self alphaValuesOf: darkForm.
							1 to: lightAlphas size do: [ :index |
							(lightAlphas at: index) = 0 ifTrue: [ self assert: (darkAlphas at: index) equals: 0 ] ].
							self assert: (self averageOpaqueLuminanceOf: darkForm) > 0.65 description: (String streamContents: [ :stream |
										 stream nextPutAll: 'Dark-adapted OPERDIcons>>#'.
										 stream nextPutAll: selector asString.
										 stream nextPutAll: ' must achieve luminance above 0.65' ]) ] ] ]
]

{ #category : 'tests' }
OPERDIconsTest >> testAllIconsHaveNoOpaqueLightGrayMattePixels [

	OPIconThemeAdapter useUITheme: PharoLightTheme new during: [
			OPIcons resetIcons.
			OPERDIcons iconSelectors do: [ :selector |
					| form32 bits opaqueLightCount |
					form32 := ((OPERDIcons perform: selector) asFormOfDepth: 32) deepCopy.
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
					self assert: opaqueLightCount equals: 0 ] ]
]

{ #category : 'tests' }
OPERDIconsTest >> testDiagramIconHasStandard16x16Extent [

	self assert: OPERDIcons opErdDiagramIcon extent equals: 16 @ 16
]

{ #category : 'tests' }
OPERDIconsTest >> testInheritsFromOPIconsAndResolvesThroughIconProvider [

	| expectedSelectors provider |
	expectedSelectors := #( #opErdAttributeIcon #opErdConnectionIcon #opErdCustomStateIcon #opErdDerivedAttributeIcon
	                        #opErdDiagramIcon #opErdDisjointExtensionIcon #opErdEntityIcon #opErdIdentifyingRelationIcon
	                        #opErdInheritanceConnectionIcon #opErdKeyAttributeIcon #opErdMultivaluedAttributeIcon
	                        #opErdOverlappingExtensionIcon #opErdRelationIcon #opErdTotalConnectionIcon #opErdUnionExtensionIcon
	                        #opErdWeakEntityIcon ).
	self assert: OPERDIcons superclass identicalTo: OPIcons.
	self assertCollection: OPERDIcons iconSelectors hasSameElements: expectedSelectors.
	provider := OPIconProvider new.
	OPIconThemeAdapter useUITheme: PharoDarkTheme new during: [
			| resolvedIcon |
			resolvedIcon := provider iconNamed: #opErdEntityIcon ifAbsent: [ nil ].
			self assert: resolvedIcon isForm description: 'OPIconProvider must resolve OPERDIcons selectors'.
			self assert: resolvedIcon identicalTo: OPERDIcons opErdEntityIcon ]
]
