"
I am the view model for OPErdExtensions.
I provide icons and form-building specifications to the workbench and UI layers without direct GUI dependencies.
"
Class {
	#name : 'OPErdExtensionsViewModel',
	#superclass : 'OPErdNodeViewModel',
	#category : 'OpenPonk-ERD-ViewModels',
	#package : 'OpenPonk-ERD',
	#tag : 'ViewModels'
}

{ #category : 'accessing' }
OPErdExtensionsViewModel class >> modelClass [ ^ OPErdExtensions
]

{ #category : 'forms' }
OPErdExtensionsViewModel >> buildEditorForm: aForm [
	"Build declarative editor form for extension states."
	super buildEditorForm: aForm.
	aForm bindCheckbox: 'Disjoint' property: #isDisjoint.
	aForm bindCheckbox: 'Union' property: #isUnion.
	aForm bindCheckbox: 'Overlapping' property: #isOverlapping
]

{ #category : 'undo/redo' }
OPErdExtensionsViewModel >> commandForProperty: aSymbol accessor: anAccessor oldValue: anOldValue newValue: aNewValue [
	"Answer a composite command ensuring mutual exclusion between disjoint, union, and overlapping extensions."

	^ OPErdNodeViewModel
		  mutuallyExclusiveCommandFor: (OPPropertyChangeCommand
				   viewModel: self
				   selector: aSymbol
				   accessor: anAccessor
				   oldValue: anOldValue
				   newValue: aNewValue)
		  exclusiveProperties: #( #isDisjoint #isUnion #isOverlapping )
]

{ #category : 'accessing' }
OPErdExtensionsViewModel >> icon [
	self model isDisjoint ifTrue: [ ^ OPERDIcons opErdDisjointExtensionIcon ].
	self model isOverlapping ifTrue: [ ^ OPERDIcons opErdOverlappingExtensionIcon ].
	self model isUnion ifTrue: [ ^ OPERDIcons opErdUnionExtensionIcon ].
	^ OPERDIcons opErdCustomStateIcon
]
