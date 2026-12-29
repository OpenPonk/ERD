"
Diagram element representing an Entity-Relationship Diagram relationship edge. 
Manages rendering logic, inheritance markers, and label attachments of its underlying Roassal shape.
"
Class {
	#name : 'OPErdTransitionShape',
	#superclass : 'OPEdge',
	#instVars : [
		'total'
	],
	#category : 'OpenPonk-ERD-DiagramElements',
	#package : 'OpenPonk-ERD',
	#tag : 'DiagramElements'
}

{ #category : 'accessing' }
OPErdTransitionShape >> attachedShapes [

	^ super attachedShapes , { total }
]

{ #category : 'initialization' }
OPErdTransitionShape >> createOwnedElementsWithoutController [

	self ownedElements ifNotEmpty: [ ^ self ].
	OPErdTransitionLabel in: self
]

{ #category : 'rendering' }
OPErdTransitionShape >> inheritanceMarker [

	| inkColor |
	inkColor := self diagramTheme inkColor.
	^ RSMarker new
		  shape: (RSPolygon new
				   points: {
						   (10 @ -10).
						   (10 @ 0).
						   (0 @ 5).
						   (-10 @ 0).
						   (-10 @ -10).
						   (-9 @ -10).
						   (-9 @ 0).
						   (0 @ 4).
						   (9 @ 0).
						   (9 @ -10) };
				   border: (RSBorder new
						    color: inkColor;
						    width: 1);
				   color: inkColor;
				   cornerRadii: 10;
				   yourself);
		  offsetRatio: 0.45;
		  offset: 10;
		  yourself
]

{ #category : 'rendering' }
OPErdTransitionShape >> inheritanceMarkerNil [

	^ RSMarker new
		  shape: (RSPolygon new
				   points: { (0 @ 0) };
				   yourself);
		  yourself
]

{ #category : 'rendering' }
OPErdTransitionShape >> renderBasicShape [

	^ (self source = self target
		   ifTrue: [ OPRSBezier ]
		   ifFalse: [ OPRSPolyline ]) new
		  attachPoint: (RSBorderAttachPoint new offset: 3);
		  controlPointsController: OPRSDraggableCPController new;
		  addInteraction: OPRSDraggableControlPoints;
		  color: self diagramTheme inkColor;
		  from: self source roassalShape;
		  to: self target roassalShape;
		  yourself
]

{ #category : 'rendering' }
OPErdTransitionShape >> renderShapeDetails [

	super renderShapeDetails.
	total := (self source = self target
		          ifTrue: [ OPRSBezier ]
		          ifFalse: [ OPRSPolyline ]) new
		         width: 2;
		         color: Color transparent;
		         yourself.
	self addEventForwardingFrom: total to: self roassalShape.
	self roassalShape
		when: RSExtentChangedEvent do: [ self syncTotalControlPoints ] for: self;
		when: RSPositionChangedEvent do: [ self syncTotalControlPoints ] for: self.
	self canvas add: total
]

{ #category : 'rendering' }
OPErdTransitionShape >> syncTotalControlPoints [

	| points |
	points := self roassalShape controlPoints.
	points size < 2 ifTrue: [ ^ self ].
	total controlPoints: points copy.
	total signalUpdate
]

{ #category : 'accessing' }
OPErdTransitionShape >> total [
	^ total
]

{ #category : 'rendering' }
OPErdTransitionShape >> updateOwnRenderFromTheme [

	self updateStrokeColorFromTheme.
	self updateTotalColor.
	self modelElement isInheritance ifTrue: [ self roassalShape markerEnd: self inheritanceMarker ].
	super updateOwnRenderFromTheme.
	total signalUpdate
]

{ #category : 'rendering' }
OPErdTransitionShape >> updateRenderFromModel [

	self updateTotalStrokeWidth.
	self updateTotalColor.
	self roassalShape markerEnd: (self modelElement isInheritance
			 ifTrue: [ self inheritanceMarker ]
			 ifFalse: [ self inheritanceMarkerNil ]).
	self roassalShape update.
	self syncTotalControlPoints.
	super updateRenderFromModel.
	roassalShape signalUpdate
]

{ #category : 'rendering' }
OPErdTransitionShape >> updateRenderFromSelf [

	self isRendered ifFalse: [ ^ self ].
	super updateRenderFromSelf.
	self syncTotalControlPoints
]

{ #category : 'rendering' }
OPErdTransitionShape >> updateStrokeColorFromTheme [

	self roassalShape color: self diagramTheme inkColor
]

{ #category : 'rendering' }
OPErdTransitionShape >> updateTotalColor [

	total color: (self modelElement isTotal
			 ifTrue: [ self diagramTheme canvasColor ]
			 ifFalse: [ Color transparent ])
]

{ #category : 'rendering' }
OPErdTransitionShape >> updateTotalStrokeWidth [

	self withBaseAppearanceUpdateDo: [
			self roassalShape width: (self modelElement isTotal
					 ifTrue: [ 5 ]
					 ifFalse: [ 1 ]) ]
]
