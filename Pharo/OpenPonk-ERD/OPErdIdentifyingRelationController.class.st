"
I am a specialized controller that initializes and handles identifying relationship models, typically used in conjunction with weak entities.
"
Class {
	#name : 'OPErdIdentifyingRelationController',
	#superclass : 'OPErdRelationController',
	#category : 'OpenPonk-ERD-Controllers',
	#package : 'OpenPonk-ERD',
	#tag : 'Controllers'
}

{ #category : 'construction' }
OPErdIdentifyingRelationController >> createModelIn: aParentModel [
	^ (super createModelIn: aParentModel)
		  beIdentifying;
		  yourself
]
