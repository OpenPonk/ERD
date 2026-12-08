"
Abstract base controller for a node in an Entity-Relationship Diagram. 
Handles diagram interactions, adornments, and validates connections for ERD elements.
"
Class {
	#name : 'OPErdNodeController',
	#superclass : 'OPElementController',
	#category : 'OpenPonk-ERD-Controllers',
	#package : 'OpenPonk-ERD',
	#tag : 'Controllers'
}

{ #category : 'connecting' }
OPErdNodeController >> canBeSourceFor: aController [
	^ (aController respondsTo: #modelClass) and: 
	[ aController modelClass = OPErdTransition ]
]

{ #category : 'connecting' }
OPErdNodeController >> canBeTargetFor: aController [
	^ self canBeSourceFor: aController
]

{ #category : 'adornments' }
OPErdNodeController >> createAttributeAdornmentBy: builder [

	self
		createConnectedNodeAdornmentBy: builder
		iconShape: (RSEllipse new
				 color: Color transparent;
				 borderColor: self diagramElement diagramTheme inkColor;
				 size: 14;
				 yourself)
		nodeControllerFactory: [ OPErdAttributeController new ]
]

{ #category : 'adornments' }
OPErdNodeController >> createConnectedNodeAdornmentBy: builder iconShape: anIconShape nodeControllerFactory: aFactoryBlock [

	builder addIconShape: anIconShape action: [
			| creationTool |
			(creationTool := OPNodeCreationTool new)
				palette: self diagramController editor palette;
				factory: aFactoryBlock;
				whenCreated: [ :createdController |
						| connectionTool |
						connectionTool := OPConnectionCreationTool new
							                  palette: self diagramController editor palette;
							                  factory: [ OPErdTransitionController new ].
						self diagramController editor palette selectTool: connectionTool.
						connectionTool
							selectedControllers: { self };
							selectedControllers: { createdController }.
						self diagramController editor palette selectedTool selectedControllers: { createdController } ].
			self diagramController editor palette selectTool: creationTool ]
]

{ #category : 'adornments' }
OPErdNodeController >> createRelationAdornmentBy: builder [

	self
		createConnectedNodeAdornmentBy: builder
		iconShape: (RSPolygon new
				 color: Color transparent;
				 borderColor: self diagramElement diagramTheme inkColor;
				 points: {
						 (0 @ 2).
						 (3 @ 0).
						 (0 @ -2).
						 (-3 @ 0) };
				 size: 14;
				 yourself)
		nodeControllerFactory: [ OPErdRelationController new ]
]

{ #category : 'connecting' }
OPErdNodeController >> createTransitionAdornmentBy: builder [

	builder
		addIconShape: (RSSVGPath new
				 color: self diagramElement diagramTheme inkColor;
				 svgPath: 'M-6.3,7 L4,-3.3 L4,2 L7,-7 L-2,-4 L3.3,-4 L-7,6.3 z';
				 size: 14;
				 yourself)
		action: [
				| tool |
				(tool := OPConnectionCreationTool new)
					palette: self diagramController editor palette;
					factory: [ OPErdTransitionController new ].
				self diagramController editor palette selectTool: tool.
				tool selectedControllers: { self } ]
]

{ #category : 'construction' }
OPErdNodeController >> hookDiagramElement [

	super hookDiagramElement.
	
	self diagramElement adornmentCreationBlock: [ :builder | 
		self
			createAttributeAdornmentBy: builder;
			createRelationAdornmentBy: builder;
			createTransitionAdornmentBy: builder ]
]

{ #category : 'connecting' }
OPErdNodeController >> modelAsParent [
	^ self model owner
]

{ #category : 'diagram elements' }
OPErdNodeController >> unhookDiagramElement [

	super unhookDiagramElement.

	(self diagramElement ifNotExists: [ ^ self ]) adornmentCreationBlock: [ :builder |  ]
]
