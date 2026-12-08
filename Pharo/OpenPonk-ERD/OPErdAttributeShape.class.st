"
I am a diagram element representing an ERD attribute.
I manage the creation and updates of its underlying Roassal shape, handling rendering details such as dashed borders for derived attributes or double ellipses for multi-valued attributes.
"
Class {
	#name : 'OPErdAttributeShape',
	#superclass : 'OPErdAbstractNodeShape',
	#instVars : [
		'label',
		'innerEllipse'
	],
	#category : 'OpenPonk-ERD-DiagramElements',
	#package : 'OpenPonk-ERD',
	#tag : 'DiagramElements'
}

{ #category : 'updating' }
OPErdAttributeShape >> applyDerivedDashTo: aBorder [

	self modelElement isDerived
		ifTrue: [ aBorder dashArray: #( 6 4 ) ]
		ifFalse: [ aBorder style: nil ]
]

{ #category : 'accessing' }
OPErdAttributeShape >> attachedShapes [

	^ {
		  label.
		  innerEllipse }
]

{ #category : 'rendering' }
OPErdAttributeShape >> renderBasicShape [

	^ RSEllipse new
		  radius: 20;
		  width: 70;
		  color: self diagramTheme surfaceColor;
		  border: (RSBorder new
				   color: self diagramTheme inkColor;
				   width: 1.5;
				   yourself);
		  yourself
]

{ #category : 'rendering' }
OPErdAttributeShape >> renderShapeDetails [

	super renderShapeDetails.

	label := RSLabel new
		         color: self diagramTheme textColor;
		         height: 11;
		         width: 10;
		         model: self;
		         yourself.
	RSLocation new stick: label on: self roassalShape.
	innerEllipse := RSEllipse new
		                radius: self roassalShape radius - 3;
		                width: self roassalShape width - 7;
		                height: self roassalShape height - 7;
		                color: Color transparent;
		                border: (RSBorder new
				                 color: Color transparent;
				                 width: 1.5;
				                 yourself);
		                yourself.
	RSLocation new stick: innerEllipse on: self roassalShape.
	self canvas
		add: label;
		add: innerEllipse
]

{ #category : 'updating' }
OPErdAttributeShape >> updateDerivedBorder [

	self applyDerivedDashTo: self roassalShape border.
	self roassalShape propertyAt: OPRSSelectable ifPresent: [ :selectable |
			| key |
			key := selectable copyKey , 'border'.
			self roassalShape properties
				at: key
				ifPresent: [ :savedBorders | savedBorders do: [ :eachBorder | self applyDerivedDashTo: eachBorder ] ] ]
]

{ #category : 'updating' }
OPErdAttributeShape >> updateDetails [

	self updateInnerEllipse.
	self updateLabel
]

{ #category : 'rendering' }
OPErdAttributeShape >> updateDetailsFromTheme [

	label color: self diagramTheme textColor.
	innerEllipse borderColor: (self modelElement isMultivalued
			 ifTrue: [ self diagramTheme inkColor ]
			 ifFalse: [ Color transparent ])
]

{ #category : 'updating' }
OPErdAttributeShape >> updateInnerEllipse [

	innerEllipse
		radius: self roassalShape radius - 3;
		width: self roassalShape width - 7;
		height: self roassalShape height - 7
]

{ #category : 'updating' }
OPErdAttributeShape >> updateLabel [
	label 
		width: self roassalShape width.
]

{ #category : 'rendering' }
OPErdAttributeShape >> updateRenderFromModel [

	label text: self modelElement name.
	"Derived Attribute - Dashed Border"
	self updateDerivedBorder.
	"Multivalued Attribute - Doubled Border"
	innerEllipse borderColor: (self modelElement isMultivalued
			 ifTrue: [ self diagramTheme inkColor ]
			 ifFalse: [ Color transparent ]).
	"Key Attribute - Corresponding Label underlined"
	self modelElement isKey
		ifTrue: [ label underline ]
		ifFalse: [ label normal ].
	self updateDetails.
	super updateRenderFromModel.
	roassalShape signalUpdate
]
