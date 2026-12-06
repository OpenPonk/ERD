"
View model for Entity-Relationship Diagram attributes. 
Provides icons, derived validation logic, and form building specifications to the workbench.
"
Class {
	#name : 'OPErdAttributeViewModel',
	#superclass : 'OPErdNodeViewModel',
	#category : 'OpenPonk-ERD-ViewModels',
	#package : 'OpenPonk-ERD',
	#tag : 'ViewModels'
}

{ #category : 'accessing' }
OPErdAttributeViewModel class >> modelClass [ ^ OPErdAttribute
]

{ #category : 'forms' }
OPErdAttributeViewModel >> buildEditorForm: aForm [
	"Build declarative editor form for attribute properties with validation on derived state."
	super buildEditorForm: aForm.
	(aForm bindCheckbox: 'Derived' property: #isDerived)
		enabled: self derivedValidation.
	aForm bindCheckbox: 'Multivalued' property: #isMultivalued.
	aForm bindCheckbox: 'Key Value' property: #isKey
]

{ #category : 'undo/redo' }
OPErdAttributeViewModel >> commandForProperty: aSymbol accessor: anAccessor oldValue: anOldValue newValue: aNewValue [
	"Answer a composite command ensuring mutual exclusion between key, derived, and multivalued attributes."

	^ OPErdNodeViewModel
		  mutuallyExclusiveCommandFor: (OPPropertyChangeCommand
				   viewModel: self
				   selector: aSymbol
				   accessor: anAccessor
				   oldValue: anOldValue
				   newValue: aNewValue)
		  exclusiveProperties: #( #isKey #isDerived #isMultivalued )
]

{ #category : 'validation' }
OPErdAttributeViewModel >> derivedValidation [

	^ (self model incoming allSatisfy: [ :each | self validDerivedSources includes: each source class ]) and: [
		  self model outgoing allSatisfy: [ :each | self validDerivedTargets includes: each target class ] ]
]

{ #category : 'accessing' }
OPErdAttributeViewModel >> icon [
	self model isDerived ifTrue: [ ^ OPERDIcons opErdDerivedAttributeIcon ].
	self model isKey ifTrue: [ ^ OPERDIcons opErdKeyAttributeIcon ].
	self model isMultivalued ifTrue: [ ^ OPERDIcons opErdMultivaluedAttributeIcon ].
	^ OPERDIcons opErdAttributeIcon
]

{ #category : 'testing' }
OPErdAttributeViewModel >> sourceIsValid: aModel [

	(self model isDerived or: [ self model isKey ]) ifFalse: [
		aModel class == self model class ifTrue: [
			^ aModel uuid ~~ self model uuid and: [ (aModel isDerived or: [ aModel isKey ]) not ] ] ].
	^ self validSources includes: aModel class
]

{ #category : 'accessing - DirectedRelationship' }
OPErdAttributeViewModel >> validDerivedSources [
	^ { OPErdEntity. OPErdRelation. }
]

{ #category : 'accessing - DirectedRelationship' }
OPErdAttributeViewModel >> validDerivedTargets [
	^ { OPErdEntity. }
]

{ #category : 'accessing - DirectedRelationship' }
OPErdAttributeViewModel >> validSources [
	self model isKey ifTrue: [ ^ { OPErdEntity } ].
	self model isDerived ifTrue: [ ^ { OPErdEntity } ].
	^ { OPErdEntity . OPErdRelation }
]
