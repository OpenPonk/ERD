"
I am a diagram element representing an ERD extension (generalization/specialization).
I handle the rendering of its underlying Roassal shape and label corresponding to the type of extension (e.g., overlapping, disjoint, union).
"
Class {
	#name : 'OPErdExtensionsShape',
	#superclass : 'OPErdAbstractNodeShape',
	#instVars : [
		'label'
	],
	#category : 'OpenPonk-ERD-DiagramElements',
	#package : 'OpenPonk-ERD',
	#tag : 'DiagramElements'
}

{ #category : 'accessing' }
OPErdExtensionsShape >> attachedShapes [

	^ { label }
]

{ #category : 'rendering' }
OPErdExtensionsShape >> renderBasicShape [

	^ RSEllipse new
		  width: 42;
		  height: 42;
		  color: self diagramTheme surfaceColor;
		  border: (RSBorder new
				   color: self diagramTheme inkColor;
				   width: 1.5;
				   yourself);
		  yourself
]

{ #category : 'rendering' }
OPErdExtensionsShape >> renderShapeDetails [

	super renderShapeDetails.

	label := RSLabel new
		         color: self diagramTheme textColor;
		         height: self roassalShape height / 4;
		         width: self roassalShape width;
		         fontSize: self roassalShape height / 4;
		         model: self;
		         yourself.
	RSLocation new
		stick: label on: self roassalShape;
		center.
	self canvas add: label
]

{ #category : 'updating' }
OPErdExtensionsShape >> updateDetails [

	self updateLabel
]

{ #category : 'rendering' }
OPErdExtensionsShape >> updateDetailsFromTheme [

	label color: self diagramTheme textColor
]

{ #category : 'updating' }
OPErdExtensionsShape >> updateLabel [
	label
		height: (self roassalShape height / 4);
		width: (self roassalShape width).
	((self roassalShape height \\ 10) <= 1)
		ifTrue: [ label fontSize: (self roassalShape width / 4) ]
]

{ #category : 'rendering' }
OPErdExtensionsShape >> updateRenderFromModel [
	
	(self modelElement isUnion
			 ifTrue: [ label text: 'U'. ]
			 ifFalse: [ self modelElement isDisjoint
								ifTrue: [ label text: 'd'.]
								ifFalse: [ self modelElement isOverlapping
												ifTrue: [ label text: 'O'. ]
												ifFalse: [ label text: self modelElement name ] ] ]).
	self roassalShape width: (self roassalShape height).
	self updateDetails.
	super updateRenderFromModel.
	roassalShape signalUpdate
]
