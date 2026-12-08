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
		         attachPoint: (RSBorderAttachPoint new offset: 3);
		         controlPointsController: OPRSDraggableCPController new;
		         addInteraction: OPRSDraggableControlPoints;
		         color: Color transparent;
		         from: self source roassalShape;
		         to: self target roassalShape;
		         yourself.
	RSLocation new stick: total on: self roassalShape.
	self canvas add: total
]

{ #category : 'accessing' }
OPErdTransitionShape >> total [
	^ total
]

{ #category : 'rendering' }
OPErdTransitionShape >> updateRenderFromModel [

	total color: (self modelElement isTotal
			 ifTrue: [ self diagramTheme inkColor ]
			 ifFalse: [ Color transparent ]).
	self roassalShape markerEnd: (self modelElement isInheritance
			 ifTrue: [ self inheritanceMarker ]
			 ifFalse: [ self inheritanceMarkerNil ]).
	total basicTranslateBy: 2.
	self roassalShape update.
	total update.
	super updateRenderFromModel.
	roassalShape signalUpdate
]

{ #category : 'rendering' }
OPErdTransitionShape >> updateRenderFromTheme [

	self isRendered ifFalse: [ ^ self ].
	self updateStrokeColorFromTheme.
	total color: (self modelElement isTotal
			 ifTrue: [ self diagramTheme inkColor ]
			 ifFalse: [ Color transparent ]).
	self modelElement isInheritance ifTrue: [ self roassalShape markerEnd: self inheritanceMarker ].
	super updateRenderFromTheme.
	self roassalShape signalUpdate.
	total signalUpdate
]

{ #category : 'rendering' }
OPErdTransitionShape >> updateStrokeColorFromTheme [

	self roassalShape propertyAt: OPRSSelectable ifPresent: [ :selectable |
			| key |
			key := selectable copyKey , 'color'.
			self roassalShape properties at: key ifPresent: [
					self roassalShape properties at: key put: (OrderedCollection with: self diagramTheme inkColor).
					self roassalShape color: self diagramTheme selectionColor.
					^ self ] ].
	self roassalShape color: self diagramTheme inkColor
]
