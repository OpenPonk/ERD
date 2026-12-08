"
I am a diagram element representing an ERD relationship.
I manage the creation and updates of its underlying Roassal shape, such as drawing a double-bordered diamond if the relationship is identifying.
"
Class {
	#name : 'OPErdRelationShape',
	#superclass : 'OPErdAbstractNodeShape',
	#instVars : [
		'label',
		'identifying'
	],
	#category : 'OpenPonk-ERD-DiagramElements',
	#package : 'OpenPonk-ERD',
	#tag : 'DiagramElements'
}

{ #category : 'accessing' }
OPErdRelationShape >> attachedShapes [

	^ {
		  label.
		  identifying }
]

{ #category : 'rendering' }
OPErdRelationShape >> renderBasicShape [

	^ RSPolygon new
		  points: {
				  (0 @ 24).
				  (35 @ 0).
				  (0 @ -24).
				  (-35 @ 0) };
		  color: self diagramTheme surfaceColor;
		  borderColor: self diagramTheme inkColor;
		  yourself
]

{ #category : 'rendering' }
OPErdRelationShape >> renderShapeDetails [

	super renderShapeDetails.

	label := RSLabel new
		         color: self diagramTheme textColor;
		         height: 11;
		         model: self;
		         yourself.
	RSLocation new stick: label on: self roassalShape.
	identifying := RSPolygon new
		               points: {
				               (self roassalShape points first asPoint x @ (self roassalShape points first asPoint y - 3)).
				               ((self roassalShape points at: 2) asPoint x - 4 @ (self roassalShape points at: 2) asPoint y).
				               ((self roassalShape points at: 3) asPoint x @ ((self roassalShape points at: 3) asPoint y + 3)).
				               ((self roassalShape points at: 4) asPoint x + 4 @ (self roassalShape points at: 4) asPoint y) };
		               color: Color transparent;
		               borderColor: Color transparent;
		               yourself.

	self addEventForwardingFrom: identifying to: self roassalShape.

	RSLocation new stick: identifying on: self roassalShape.
	self canvas
		add: label;
		add: identifying
]

{ #category : 'rendering' }
OPErdRelationShape >> updateDetailsFromTheme [

	label color: self diagramTheme textColor.
	identifying borderColor: (self modelElement isIdentifying
			 ifTrue: [ self diagramTheme inkColor ]
			 ifFalse: [ Color transparent ])
]

{ #category : 'rendering' }
OPErdRelationShape >> updateRenderFromModel [

	label text: self modelElement name.
	identifying borderColor: (self modelElement isIdentifying
			 ifTrue: [ self diagramTheme inkColor ]
			 ifFalse: [ Color transparent ]).
	identifying points: {
			(self roassalShape points first asPoint x @ (self roassalShape points first asPoint y - 3)).
			((self roassalShape points at: 2) asPoint x - 4 @ (self roassalShape points at: 2) asPoint y).
			((self roassalShape points at: 3) asPoint x @ ((self roassalShape points at: 3) asPoint y + 3)).
			((self roassalShape points at: 4) asPoint x + 4 @ (self roassalShape points at: 4) asPoint y) }.
	RSLocation new stick: identifying on: self roassalShape.
	super updateRenderFromModel.
	roassalShape signalUpdate
]
