"
I am a diagram element representing an ERD entity.
I manage the creation and updates of its underlying Roassal shape, including displaying a double border if the entity is marked as weak.
"
Class {
	#name : 'OPErdEntityShape',
	#superclass : 'OPErdAbstractNodeShape',
	#instVars : [
		'label',
		'weak'
	],
	#category : 'OpenPonk-ERD-DiagramElements',
	#package : 'OpenPonk-ERD',
	#tag : 'DiagramElements'
}

{ #category : 'accessing' }
OPErdEntityShape >> attachedShapes [

	^ {
		  label.
		  weak }
]

{ #category : 'rendering' }
OPErdEntityShape >> renderBasicShape [

	^ RSBox new
		  height: 50;
		  width: 70;
		  color: self diagramTheme surfaceColor;
		  border: (RSBorder new
				   color: self diagramTheme inkColor;
				   width: 1.5;
				   yourself);
		  yourself
]

{ #category : 'rendering' }
OPErdEntityShape >> renderShapeDetails [

	super renderShapeDetails.
	label := RSLabel new
		         color: self diagramTheme textColor;
		         height: 11;
		         model: self;
		         yourself.
	RSLocation new stick: label on: self roassalShape.
	weak := RSBox new
		        height: self roassalShape height - 7;
		        width: self roassalShape width - 7;
		        color: Color transparent;
		        border: (RSBorder new
				         color: Color transparent;
				         width: 1.5;
				         yourself);
		        yourself.

	self addEventForwardingFrom: weak to: self roassalShape.
	self addEventForwardingFrom: label to: self roassalShape.

	"Size changing according to main shape"
	RSLocation new stick: weak on: self roassalShape.
	self canvas
		add: label;
		add: weak
]

{ #category : 'rendering' }
OPErdEntityShape >> updateDetailsFromTheme [

	label color: self diagramTheme textColor.
	weak borderColor: (self modelElement isWeak
			 ifTrue: [ self diagramTheme inkColor ]
			 ifFalse: [ Color transparent ])
]

{ #category : 'rendering' }
OPErdEntityShape >> updateRenderFromModel [

	label text: self modelElement name.
	weak borderColor: (self modelElement isWeak
			 ifTrue: [ self diagramTheme inkColor ]
			 ifFalse: [ Color transparent ]).
	weak height: self roassalShape height - 7.
	weak width: self roassalShape width - 7.
	self roassalShape width: self roassalShape height * 1.4.
	super updateRenderFromModel.
	roassalShape signalUpdate
]
