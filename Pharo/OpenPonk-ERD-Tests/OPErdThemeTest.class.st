"
Verifies OPDiagramTheme rendering, live theme switching, real dashed derived-attribute borders, selection restoration, and selection adornment icon refreshing across ERD diagram elements.
"
Class {
	#name : 'OPErdThemeTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-ERD-Tests-DiagramElements',
	#package : 'OpenPonk-ERD-Tests',
	#tag : 'DiagramElements'
}

{ #category : 'helpers' }
OPErdThemeTest >> adornmentIconsFor: aShape in: aCanvas [

	^ aCanvas shapes select: [ :each | each model == aShape and: [ each class ~= RSBox ] ]
]

{ #category : 'helpers' }
OPErdThemeTest >> assertAdornmentIcons: adornmentIcons haveInkColor: expectedColor [

	self assert: adornmentIcons size equals: 3.
	self assert: (adornmentIcons detect: [ :each | each class = RSEllipse ]) borderColor equals: expectedColor.
	self assert: (adornmentIcons detect: [ :each | each class = RSPolygon ]) borderColor equals: expectedColor.
	self assert: (adornmentIcons detect: [ :each | each class = RSSVGPath ]) color equals: expectedColor
]

{ #category : 'tests' }
OPErdThemeTest >> testDerivedAttributeBorderUpdatePreservesSelectionAndHighlight [

	| lightTheme darkTheme canvas attributeModel attributeShape selectable |
	lightTheme := OPDiagramTheme light.
	darkTheme := OPDiagramTheme dark.
	canvas := RSCanvas new.
	canvas @ OPRSSelectableCanvas.
	attributeModel := OPErdAttribute new
		                  name: 'age';
		                  yourself.
	attributeShape := nil.
	selectable := nil.

	OPDiagramTheme use: lightTheme during: [
			attributeShape := (OPErdAttributeShape forModelElement: attributeModel)
				                  renderIn: canvas;
				                  yourself.
			selectable := attributeShape roassalShape propertyAt: OPRSSelectable.
			(OPRSAppearanceState forShape: attributeShape roassalShape)
				setStrokeOfLayerKey: #validation
				priority: 100
				color: lightTheme errorColor
				width: nil.
			selectable announceHighlight: attributeShape roassalShape source: canvas.
			self assert: attributeShape roassalShape borderColor equals: lightTheme selectionColor.

			attributeModel isDerived: true.
			attributeShape updateDerivedBorder.
			self assert: attributeShape roassalShape borderColor equals: lightTheme selectionColor.
			self assert: attributeShape roassalShape border dashArray equals: #( 6 4 ) ].

	OPDiagramTheme use: darkTheme during: [
			attributeShape updateRenderFromTheme.
			self assert: attributeShape roassalShape borderColor equals: darkTheme selectionColor.
			self assert: attributeShape roassalShape border dashArray equals: #( 6 4 ).

			selectable announceUnHightlight: attributeShape roassalShape source: canvas.
			self assert: attributeShape roassalShape borderColor equals: lightTheme errorColor.
			self assert: attributeShape roassalShape border dashArray equals: #( 6 4 ).

			(OPRSAppearanceState forShape: attributeShape roassalShape) removeLayerKey: #validation.
			self assert: attributeShape roassalShape borderColor equals: darkTheme inkColor.
			self assert: attributeShape roassalShape border dashArray equals: #( 6 4 ).

			attributeModel isDerived: false.
			attributeShape updateDerivedBorder.
			self assert: attributeShape roassalShape border dashArray identicalTo: nil ]
]

{ #category : 'tests' }
OPErdThemeTest >> testNodeAdornmentsUseDiagramThemeAndRefreshLive [

	| lightTheme darkTheme erdModel entityModel project projectController diagramController canvas diagram entityController entityShape selectable |
	lightTheme := OPDiagramTheme light.
	darkTheme := OPDiagramTheme dark.
	erdModel := OPErd named: 'Adornment Theme Test'.
	entityModel := OPErdEntity named: 'Customer'.
	erdModel add: entityModel.
	project := OPProject named: 'ERD Adornment Theme'.
	project addModel: erdModel.
	projectController := OPProjectController forProject: project.
	diagramController := OPErdController new.
	projectController addDiagramController: diagramController.
	diagramController model: erdModel.
	diagram := OPOpenPonkDiagram forModelElement: erdModel.
	canvas := RSCanvas new.
	canvas @ OPRSSelectableCanvas.
	diagram canvas: canvas.
	diagramController diagramElement: diagram.
	diagramController canvasPresenter: (OPHeadlessCanvasPresenter new
			 canvas: canvas;
			 yourself).
	entityShape := nil.
	selectable := nil.

	OPDiagramTheme use: lightTheme during: [
			entityController := diagramController showWithoutDependentInDiagramModel: entityModel.
			entityShape := entityController diagramElement.
			selectable := entityShape roassalShape propertyAt: OPRSSelectable.
			selectable announceHighlight: entityShape roassalShape source: canvas.
			self assertAdornmentIcons: (self adornmentIconsFor: entityShape roassalShape in: canvas) haveInkColor: lightTheme inkColor ].

	OPDiagramTheme use: darkTheme during: [
			diagram updateRenderFromTheme.
			self assertAdornmentIcons: (self adornmentIconsFor: entityShape roassalShape in: canvas) haveInkColor: darkTheme inkColor.

			selectable announceUnHightlight: entityShape roassalShape source: canvas.
			self assertEmpty: (self adornmentIconsFor: entityShape roassalShape in: canvas) ].

	OPDiagramTheme use: lightTheme during: [
			selectable announceHighlight: entityShape roassalShape source: canvas.
			self assertAdornmentIcons: (self adornmentIconsFor: entityShape roassalShape in: canvas) haveInkColor: lightTheme inkColor.
			entityShape removeRender.
			self assertEmpty: canvas shapes ]
]

{ #category : 'tests' }
OPErdThemeTest >> testNodeShapesRenderAndSwitchThemeLiveIncludingSelection [

	| lightTheme darkTheme canvas diagram entityModel entityShape attributeModel attributeShape relationModel relationShape extensionModel extensionShape entitySelectable attributeSelectable unrenderedEntity |
	lightTheme := OPDiagramTheme light.
	darkTheme := OPDiagramTheme dark.
	canvas := RSCanvas new.
	canvas @ OPRSSelectableCanvas.
	diagram := OPOpenPonkDiagram new.
	diagram canvas: canvas.

	entityModel := (OPErdEntity named: 'Dependent')
		               beWeak;
		               yourself.
	attributeModel := (OPErdAttribute named: 'age')
		                  beDerived;
		                  yourself.
	relationModel := (OPErdRelation named: 'owns')
		                 beIdentifying;
		                 yourself.
	extensionModel := (OPErdExtensions named: 'ISA')
		                  beDisjoint;
		                  yourself.

	entityShape := (OPErdEntityShape in: diagram)
		               modelElement: entityModel;
		               yourself.
	attributeShape := (OPErdAttributeShape in: diagram)
		                  modelElement: attributeModel;
		                  yourself.
	relationShape := (OPErdRelationShape in: diagram)
		                 modelElement: relationModel;
		                 yourself.
	extensionShape := (OPErdExtensionsShape in: diagram)
		                  modelElement: extensionModel;
		                  yourself.

	unrenderedEntity := OPErdEntityShape forModelElement: (OPErdEntity named: 'Unrendered').
	unrenderedEntity updateRenderFromTheme.
	entitySelectable := nil.
	attributeSelectable := nil.

	OPDiagramTheme use: lightTheme during: [
			entityShape renderIn: canvas.
			attributeShape renderIn: canvas.
			relationShape renderIn: canvas.
			extensionShape renderIn: canvas.

			self assert: entityShape roassalShape color equals: lightTheme surfaceColor.
			self assert: entityShape roassalShape borderColor equals: lightTheme inkColor.
			self assert: entityShape attachedShapes first color equals: lightTheme textColor.
			self assert: entityShape attachedShapes second borderColor equals: lightTheme inkColor.

			"Derived attribute uses a real dashed border on roassalShape without any extra overlay ellipse"
			self assert: attributeShape attachedShapes size equals: 2.
			self assert: attributeShape roassalShape color equals: lightTheme surfaceColor.
			self assert: attributeShape roassalShape borderColor equals: lightTheme inkColor.
			self assert: attributeShape roassalShape border dashArray equals: #( 6 4 ).
			self assert: attributeShape attachedShapes first color equals: lightTheme textColor.
			self assert: attributeShape attachedShapes second borderColor equals: Color transparent.

			"Toggling derived off restores solid border cleanly"
			attributeModel
				beNormal;
				beMultivalued.
			attributeShape updateRenderFromModel.
			self assert: attributeShape roassalShape border dashArray identicalTo: nil.
			self assert: attributeShape attachedShapes second borderColor equals: lightTheme inkColor.

			"Restore derived flag and highlight entity + attribute before theme switch"
			attributeModel
				beNormal;
				beDerived.
			attributeShape updateRenderFromModel.
			self assert: attributeShape roassalShape border dashArray equals: #( 6 4 ).

			self assert: relationShape roassalShape color equals: lightTheme surfaceColor.
			self assert: relationShape roassalShape borderColor equals: lightTheme inkColor.
			self assert: relationShape attachedShapes first color equals: lightTheme textColor.
			self assert: relationShape attachedShapes second borderColor equals: lightTheme inkColor.

			self assert: extensionShape roassalShape color equals: lightTheme surfaceColor.
			self assert: extensionShape roassalShape borderColor equals: lightTheme inkColor.
			self assert: extensionShape attachedShapes first color equals: lightTheme textColor.

			entitySelectable := entityShape roassalShape propertyAt: OPRSSelectable.
			attributeSelectable := attributeShape roassalShape propertyAt: OPRSSelectable.
			entitySelectable announceHighlight: entityShape roassalShape source: canvas.
			attributeSelectable announceHighlight: attributeShape roassalShape source: canvas ].

	OPDiagramTheme use: darkTheme during: [
			diagram updateRenderFromTheme.

			self assert: relationShape roassalShape color equals: darkTheme surfaceColor.
			self assert: relationShape roassalShape borderColor equals: darkTheme inkColor.
			self assert: relationShape attachedShapes first color equals: darkTheme textColor.
			self assert: relationShape attachedShapes second borderColor equals: darkTheme inkColor.

			self assert: extensionShape roassalShape color equals: darkTheme surfaceColor.
			self assert: extensionShape roassalShape borderColor equals: darkTheme inkColor.
			self assert: extensionShape attachedShapes first color equals: darkTheme textColor.

			"Selected shapes update fill, details, active selection color, and restore dark inkColor on unhighlight"
			self assert: entityShape roassalShape color equals: darkTheme surfaceColor.
			self assert: entityShape roassalShape borderColor equals: darkTheme selectionColor.
			self assert: entityShape attachedShapes first color equals: darkTheme textColor.
			self assert: entityShape attachedShapes second borderColor equals: darkTheme inkColor.

			self assert: attributeShape roassalShape color equals: darkTheme surfaceColor.
			self assert: attributeShape roassalShape borderColor equals: darkTheme selectionColor.
			self assert: attributeShape roassalShape border dashArray equals: #( 6 4 ).
			self assert: attributeShape attachedShapes first color equals: darkTheme textColor.

			"Toggling derived while selected updates both active highlight border and saved restore border"
			attributeModel beNormal.
			attributeShape updateRenderFromModel.
			self assert: attributeShape roassalShape border dashArray identicalTo: nil.
			attributeModel beDerived.
			attributeShape updateRenderFromModel.
			self assert: attributeShape roassalShape border dashArray equals: #( 6 4 ).

			entitySelectable announceUnHightlight: entityShape roassalShape source: canvas.
			attributeSelectable announceUnHightlight: attributeShape roassalShape source: canvas.
			self assert: entityShape roassalShape borderColor equals: darkTheme inkColor.
			self assert: attributeShape roassalShape borderColor equals: darkTheme inkColor.
			self assert: attributeShape roassalShape border dashArray equals: #( 6 4 ).

			"Multivalued attribute inner ellipse also updates in dark mode"
			attributeModel
				beNormal;
				beMultivalued.
			attributeShape updateRenderFromModel.
			diagram updateRenderFromTheme.
			self assert: attributeShape attachedShapes second borderColor equals: darkTheme inkColor ].

	OPDiagramTheme use: lightTheme during: [
			diagram updateRenderFromTheme.
			self assert: entityShape roassalShape color equals: lightTheme surfaceColor.
			self assert: entityShape roassalShape borderColor equals: lightTheme inkColor.
			self assert: attributeShape attachedShapes second borderColor equals: lightTheme inkColor.
			self assert: relationShape attachedShapes second borderColor equals: lightTheme inkColor.
			self assert: extensionShape attachedShapes first color equals: lightTheme textColor ]
]

{ #category : 'tests' }
OPErdThemeTest >> testTransitionShapeAndOwnedLabelRenderAndSwitchThemeLive [

	| lightTheme darkTheme canvas diagram entityShape relationShape totalModel totalShape inheritanceModel inheritanceShape totalSelectable totalLabel unrenderedTransition |
	lightTheme := OPDiagramTheme light.
	darkTheme := OPDiagramTheme dark.
	canvas := RSCanvas new.
	canvas @ OPRSSelectableCanvas.
	diagram := OPOpenPonkDiagram new.
	diagram canvas: canvas.

	entityShape := (OPErdEntityShape in: diagram)
		               modelElement: (OPErdEntity named: 'Customer');
		               yourself.
	relationShape := (OPErdRelationShape in: diagram)
		                 modelElement: (OPErdRelation named: 'places');
		                 yourself.

	totalModel := (OPErdTransition from: entityShape modelElement to: relationShape modelElement named: '1..N')
		              beTotal;
		              yourself.
	totalShape := (OPErdTransitionShape in: diagram)
		              modelElement: totalModel;
		              source: entityShape;
		              target: relationShape;
		              yourself.

	inheritanceModel := (OPErdTransition from: entityShape modelElement to: relationShape modelElement named: 'isa')
		                    beInheritance;
		                    yourself.
	inheritanceShape := (OPErdTransitionShape in: diagram)
		                    modelElement: inheritanceModel;
		                    source: entityShape;
		                    target: relationShape;
		                    yourself.

	unrenderedTransition := OPErdTransitionShape forModelElement: totalModel.
	unrenderedTransition updateRenderFromTheme.
	totalLabel := nil.
	totalSelectable := nil.

	OPDiagramTheme use: lightTheme during: [
			entityShape renderIn: canvas.
			relationShape renderIn: canvas.
			totalShape renderIn: canvas.
			inheritanceShape renderIn: canvas.
			totalLabel := totalShape ownedElements first.

			self assert: totalShape roassalShape color equals: lightTheme inkColor.
			self assert: totalShape roassalShape border width equals: 5.
			self assert: totalShape total color equals: lightTheme canvasColor.
			self assert: totalLabel roassalShape color equals: lightTheme textColor.
			self assert: inheritanceShape roassalShape color equals: lightTheme inkColor.
			self assert: inheritanceShape total color equals: Color transparent.
			self assert: inheritanceShape roassalShape markerEnd shape color equals: lightTheme inkColor.
			self assert: inheritanceShape roassalShape markerEnd shape borderColor equals: lightTheme inkColor.

			totalSelectable := totalShape roassalShape propertyAt: OPRSSelectable.
			totalSelectable announceHighlight: totalShape roassalShape source: canvas ].

	OPDiagramTheme use: darkTheme during: [
			diagram updateRenderFromTheme.

			self assert: totalShape roassalShape color equals: darkTheme selectionColor.
			self assert: totalShape total color equals: darkTheme canvasColor.
			self assert: totalLabel roassalShape color equals: darkTheme textColor.
			self assert: inheritanceShape roassalShape color equals: darkTheme inkColor.
			self assert: inheritanceShape total color equals: Color transparent.
			self assert: inheritanceShape roassalShape markerEnd shape color equals: darkTheme inkColor.
			self assert: inheritanceShape roassalShape markerEnd shape borderColor equals: darkTheme inkColor.

			totalSelectable announceUnHightlight: totalShape roassalShape source: canvas.
			self assert: totalShape roassalShape color equals: darkTheme inkColor ].

	OPDiagramTheme use: lightTheme during: [
			diagram updateRenderFromTheme.
			self assert: totalShape roassalShape color equals: lightTheme inkColor.
			self assert: totalShape total color equals: lightTheme canvasColor.
			self assert: totalLabel roassalShape color equals: lightTheme textColor.
			self assert: inheritanceShape roassalShape markerEnd shape color equals: lightTheme inkColor.
			self assert: inheritanceShape roassalShape markerEnd shape borderColor equals: lightTheme inkColor ]
]
