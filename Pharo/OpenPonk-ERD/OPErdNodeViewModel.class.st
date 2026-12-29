"
Abstract view model for Entity-Relationship Diagram nodes. 
Manages hierarchy logic and child dependencies for the workbench integration.
"
Class {
	#name : 'OPErdNodeViewModel',
	#superclass : 'OPModelObjectViewModel',
	#category : 'OpenPonk-ERD-ViewModels',
	#package : 'OpenPonk-ERD',
	#tag : 'ViewModels'
}

{ #category : 'testing' }
OPErdNodeViewModel class >> isAbstract [

	^ self = OPErdNodeViewModel
]

{ #category : 'accessing' }
OPErdNodeViewModel class >> modelClass [ ^ OPErdNode
]

{ #category : 'undo/redo' }
OPErdNodeViewModel class >> mutuallyExclusiveCommandFor: aCommand exclusiveProperties: exclusiveProperties [

	| selectedProperty otherProperties composite viewModel |
	selectedProperty := aCommand selector.
	((exclusiveProperties includes: selectedProperty) and: [ aCommand newValue == true ]) ifFalse: [ ^ nil ].
	viewModel := aCommand viewModel.
	otherProperties := exclusiveProperties reject: [ :each | each = selectedProperty ].
	composite := OPCompositeCommand new.
	composite add: aCommand.
	otherProperties do: [ :eachProperty |
			| currentPropertyValue |
			currentPropertyValue := viewModel model perform: eachProperty.
			currentPropertyValue ifTrue: [
					composite add: (OPPropertyChangeCommand
							 viewModel: viewModel
							 selector: eachProperty
							 accessor: (OPModelPropertyAccessor on: eachProperty)
							 oldValue: currentPropertyValue
							 newValue: false) ] ].
	composite commands size = 1 ifTrue: [ ^ composite commands first ].
	^ composite
]

{ #category : 'accessing' }
OPErdNodeViewModel >> childrenModels [

	^ (self model outgoing asOrderedCollection
		   addAll: self model incoming;
		   removeDuplicates;
		   yourself) asArray
]

{ #category : 'accessing' }
OPErdNodeViewModel >> dependentElements [

	^ self model incoming asOrderedCollection
		  addAll: self model outgoing;
		  removeDuplicates;
		  yourself
]
