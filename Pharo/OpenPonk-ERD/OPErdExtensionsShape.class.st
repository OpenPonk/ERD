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

	| referenceDimension |
	referenceDimension := self roassalShape width min: self roassalShape height.
	label
		height: self roassalShape height / 4;
		width: self roassalShape width.
	self roassalShape height \\ 10 <= 1 ifTrue: [ label fontSize: referenceDimension / 4 ]
]

{ #category : 'rendering' }
OPErdExtensionsShape >> updateRenderFromModel [

	label text: (self modelElement isUnion
			 ifTrue: [ 'U' ]
			 ifFalse: [
					 self modelElement isDisjoint
						 ifTrue: [ 'd' ]
						 ifFalse: [
								 self modelElement isOverlapping
									 ifTrue: [ 'O' ]
									 ifFalse: [ self modelElement name ] ] ]).
	self updateDetails.
	super updateRenderFromModel.
	roassalShape signalUpdate
]
