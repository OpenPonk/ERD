"
I am a specialized controller that initializes and handles weak entity models in an ERD diagram.
I enforce connection rules, such as valid targets for weak entities.
"
Class {
	#name : 'OPErdWeakEntityController',
	#superclass : 'OPErdEntityController',
	#category : 'OpenPonk-ERD-Controllers',
	#package : 'OpenPonk-ERD',
	#tag : 'Controllers'
}

{ #category : 'construction' }
OPErdWeakEntityController >> createModelIn: aParentModel [
	^ (super createModelIn: aParentModel)
		  beWeak;
		  yourself
]
