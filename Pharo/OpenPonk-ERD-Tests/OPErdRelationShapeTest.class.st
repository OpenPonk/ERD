"
I verify visual cleanup of ERD relation shapes and their attached canvas elements.
"
Class {
	#name : 'OPErdRelationShapeTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-ERD-Tests-DiagramElements',
	#package : 'OpenPonk-ERD-Tests',
	#tag : 'DiagramElements'
}

{ #category : 'tests' }
OPErdRelationShapeTest >> testRemoveRenderCleansUpAttachedShapesFromCanvas [

	| canvas relation shape |
	canvas := RSCanvas new.
	relation := OPErdRelation new name: 'Places'.
	shape := OPErdRelationShape forModelElement: relation.
	shape renderIn: canvas.

	self assertCollection: (canvas shapes collect: #class) includesAll: {
			RSLabel.
			RSPolygon }.

	shape removeRender.

	self denyCollection: (canvas shapes collect: #class) includesAny: {
			RSLabel.
			RSPolygon }.
	self assertEmpty: canvas shapes
]

{ #category : 'tests' }
OPErdRelationShapeTest >> testRemoveRenderCleansUpEntityAndAttributeAttachedShapesFromCanvas [

	| canvas entityShape attributeShape |
	canvas := RSCanvas new.
	entityShape := OPErdEntityShape forModelElement: (OPErdEntity named: 'Customer').
	attributeShape := OPErdAttributeShape forModelElement: (OPErdAttribute named: 'name').
	entityShape renderIn: canvas.
	attributeShape renderIn: canvas.
	self denyEmpty: canvas shapes.

	entityShape removeRender.
	attributeShape removeRender.
	self assertEmpty: canvas shapes
]

{ #category : 'tests' }
OPErdRelationShapeTest >> testUpdateRenderFromModelDoesNotLeakLocationSubscriptionsAndKeepsIdentifyingAligned [

	| canvas relation shape subscriptionsBefore identifyingShape labelShape |
	canvas := RSCanvas new.
	relation := OPErdRelation named: 'Places'.
	shape := OPErdRelationShape forModelElement: relation.
	shape renderIn: canvas.

	subscriptionsBefore := shape roassalShape announcer subscriptions subscriptions size.
	5 timesRepeat: [
			relation
				isIdentifying: true;
				name: 'Owns'.
			shape updateRenderFromModel ].

	self assert: shape roassalShape announcer subscriptions subscriptions size equals: subscriptionsBefore.

	shape roassalShape translateTo: 80 @ 60.
	labelShape := shape attachedShapes first.
	identifyingShape := shape attachedShapes second.
	self assert: labelShape position equals: 80 @ 60.
	self assert: identifyingShape position equals: 80 @ 60
]
