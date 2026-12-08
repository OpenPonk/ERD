"
Abstract base class for visual representations of Entity-Relationship Diagram nodes. 
Provides basic adornment behavior and interaction definitions for the diagram.
"
Class {
	#name : 'OPErdAbstractNodeShape',
	#superclass : 'OPBoundNode',
	#instVars : [
		'adornmentCreationBlock',
		'adornmentBuilder'
	],
	#category : 'OpenPonk-ERD-DiagramElements',
	#package : 'OpenPonk-ERD',
	#tag : 'DiagramElements'
}

{ #category : 'accessing' }
OPErdAbstractNodeShape >> adornmentCreationBlock: aBlock [

	adornmentCreationBlock := aBlock
]

{ #category : 'interactions' }
OPErdAbstractNodeShape >> configuredAdornmentBuilder [

	| builder |
	builder := OPRSAdornmentBuilder new.
	builder horizontalLocation
		outer;
		right.
	builder verticalLocation
		inner;
		top.
	builder directionDown.
	adornmentCreationBlock value: builder.
	^ builder
]

{ #category : 'interactions' }
OPErdAbstractNodeShape >> hideAdornments [

	adornmentBuilder ifNil: [ ^ self ].
	adornmentBuilder hide.
	adornmentBuilder := nil
]

{ #category : 'removing' }
OPErdAbstractNodeShape >> removeRender [

	self hideAdornments.
	super removeRender
]

{ #category : 'rendering' }
OPErdAbstractNodeShape >> renderShapeDetails [

	self roassalShape
		when: RSExtentChangedEvent
		do: [ self updateRenderFromModel ]
		for: self.

	super renderShapeDetails
]

{ #category : 'interactions' }
OPErdAbstractNodeShape >> selectableInteraction [

	| selectableInteraction |
	selectableInteraction := OPRSSelectable highlightBorderColorBlue.
	adornmentCreationBlock ifNil: [ ^ selectableInteraction ].
	selectableInteraction
		when: RSHighlightEvent do: [ :event | self showAdornmentsOn: event shape ] for: self;
		when: RSUnHighlightEvent do: [ self hideAdornments ] for: self.
	^ selectableInteraction
]

{ #category : 'interactions' }
OPErdAbstractNodeShape >> shouldBeResizableByUser [

	^ true
]

{ #category : 'interactions' }
OPErdAbstractNodeShape >> showAdornmentsOn: aShape [

	self hideAdornments.
	adornmentBuilder := self configuredAdornmentBuilder.
	adornmentBuilder showOn: aShape
]

{ #category : 'rendering' }
OPErdAbstractNodeShape >> updateBorderColorFromTheme [

	self roassalShape propertyAt: OPRSSelectable ifPresent: [ :selectable |
			| key |
			key := selectable copyKey , 'border'.
			self roassalShape properties at: key ifPresent: [ :savedBorders |
					savedBorders do: [ :eachBorder | eachBorder color: self diagramTheme inkColor ].
					self roassalShape borderColor: self diagramTheme selectionColor.
					^ self ] ].
	self roassalShape borderColor: self diagramTheme inkColor
]

{ #category : 'rendering' }
OPErdAbstractNodeShape >> updateDetailsFromTheme [

	self subclassResponsibility
]

{ #category : 'rendering' }
OPErdAbstractNodeShape >> updateRenderFromTheme [

	self isRendered ifFalse: [ ^ self ].
	self roassalShape color: self diagramTheme surfaceColor.
	self updateBorderColorFromTheme.
	self updateDetailsFromTheme.
	adornmentBuilder ifNotNil: [ self showAdornmentsOn: self roassalShape ].
	super updateRenderFromTheme.
	self roassalShape signalUpdate
]
