"
Tests controller behaviors, name editing, and rectangular rendering for ERD regular entities.
"
Class {
	#name : 'OPErdEntityControllerTest',
	#superclass : 'OPControllerOfErdTest',
	#category : 'OpenPonk-ERD-Tests-Controllers',
	#package : 'OpenPonk-ERD-Tests',
	#tag : 'Controllers'
}

{ #category : 'constants' }
OPErdEntityControllerTest class >> diagramElementClass [
	"Answer the shape class representing an entity."

	^ OPErdEntityShape
]

{ #category : 'constants' }
OPErdEntityControllerTest >> controllerClass [
	"Answer the controller class under test."

	^ OPErdEntityController
]

{ #category : 'constants' }
OPErdEntityControllerTest >> modelClass [
	"Answer the model class under test."

	^ OPErdEntity
]

{ #category : 'tests' }
OPErdEntityControllerTest >> testAdornmentsSelectAttributeRelationAndTransitionTools [

	| palette mockEditor mockWorkbench capturedActions mockBuilder attributeTool attributeModel attributeController relationTool relationModel relationController transitionTool createdTransitions |
	diagramController model add: model.
	controller := diagramController showWithoutDependentInDiagramModel: model.
	mockWorkbench := Mock new.
	mockEditor := Mock new.
	mockEditor stub workbench willReturn: mockWorkbench.
	palette := OPPalette new.
	palette owner: mockEditor.
	palette createPaletteFor: diagramController.
	mockEditor stub palette willReturn: palette.
	diagramController editor: mockEditor.
	[
		capturedActions := OrderedCollection new.
		mockBuilder := Mock new.
		(mockBuilder stub addIconShape: Any action: Any) will: [ :iconShape :actionBlock | capturedActions add: actionBlock ].

		(controller diagramElement instVarNamed: #adornmentCreationBlock) value: mockBuilder.
		self assert: capturedActions size equals: 3.

		capturedActions first value.
		attributeTool := palette selectedTool.
		self assert: attributeTool class identicalTo: OPNodeCreationTool.
		self assert: (attributeTool instVarNamed: #factory) value class identicalTo: OPErdAttributeController.
		attributeModel := OPErdAttribute named: 'attr'.
		diagramController model add: attributeModel.
		attributeController := diagramController showWithoutDependentInDiagramModel: attributeModel.
		(attributeTool instVarNamed: #onComplete) value: attributeController.
		self assert: palette selectedTool class identicalTo: OPSelectionTool.

		capturedActions second value.
		relationTool := palette selectedTool.
		self assert: relationTool class identicalTo: OPNodeCreationTool.
		self assert: (relationTool instVarNamed: #factory) value class identicalTo: OPErdRelationController.
		relationModel := OPErdRelation named: 'rel'.
		diagramController model add: relationModel.
		relationController := diagramController showWithoutDependentInDiagramModel: relationModel.
		(relationTool instVarNamed: #onComplete) value: relationController.
		self assert: palette selectedTool class identicalTo: OPSelectionTool.

		createdTransitions := diagramController model transitions.
		self assert: createdTransitions size equals: 2.
		self assert: createdTransitions first source identicalTo: controller model.
		self assert: createdTransitions first target identicalTo: attributeModel.
		self assert: createdTransitions second source identicalTo: controller model.
		self assert: createdTransitions second target identicalTo: relationModel.

		capturedActions third value.
		transitionTool := palette selectedTool.
		self assert: transitionTool class identicalTo: OPConnectionCreationTool.
		self assert: (transitionTool instVarNamed: #factory) value class identicalTo: OPErdTransitionController ] ensure: [
		diagramController editor: nil ]
]

{ #category : 'tests' }
OPErdEntityControllerTest >> testCanBeSourceFor [

	self
		assert: (controller canBeSourceFor: OPErdTransitionController new)
		description: 'Entity controller should accept regular transition as source'.
	self
		assert: (controller canBeSourceFor: OPErdTotalTransitionController new)
		description: 'Entity controller should accept total transition as source'.
	self
		assert: (controller canBeSourceFor: OPErdInheritanceTransitionController new)
		description: 'Entity controller should accept inheritance transition as source'.
	self
		deny: (controller canBeSourceFor: OPErdEntityController new)
		description: 'Entity controller must reject non-transition controller as source'
]

{ #category : 'tests' }
OPErdEntityControllerTest >> testCanBeTargetFor [

	| otherEntityController regularRelationController identifyingRelationController attributeController extensionController weakViaFactoryController |
	self prepareToShow.
	otherEntityController := self showNewModelInDiagram: (OPErdEntity named: 'Order').
	regularRelationController := self showNewModelInDiagram: (OPErdRelation named: 'places').
	identifyingRelationController := self showNewModelInDiagram: ((OPErdRelation named: 'contains')
			                                  beIdentifying;
			                                  yourself).
	attributeController := self showNewModelInDiagram: (OPErdAttribute named: 'name').
	extensionController := self showNewModelInDiagram: (OPErdExtensions named: 'ISA').

	self
		assert: (controller canBeTargetFor: (self connection: OPErdTransitionController from: regularRelationController))
		description: 'Regular entity should accept regular transition from relation'.
	self
		assert: (controller canBeTargetFor: (self connection: OPErdTransitionController from: attributeController))
		description: 'Regular entity should accept regular transition from attribute'.
	self
		assert: (controller canBeTargetFor: (self connection: OPErdTransitionController from: extensionController))
		description: 'Regular entity should accept regular transition from extension'.
	self
		deny: (controller canBeTargetFor: (self connection: OPErdTransitionController from: otherEntityController))
		description: 'Regular entity must reject regular transition from another entity'.

	self
		assert: (controller canBeTargetFor: (self connection: OPErdTotalTransitionController from: regularRelationController))
		description: 'Regular entity should accept total transition from non-identifying relation'.
	self
		deny: (controller canBeTargetFor: (self connection: OPErdTotalTransitionController from: identifyingRelationController))
		description: 'Regular entity must reject total transition from identifying relation'.
	self
		assert: (controller canBeTargetFor: (self connection: OPErdTotalTransitionController from: extensionController))
		description: 'Regular entity should accept total transition from extension'.
	self
		deny: (controller canBeTargetFor: (self connection: OPErdTotalTransitionController from: otherEntityController))
		description: 'Regular entity must reject total transition from another entity'.
	self
		deny: (controller canBeTargetFor: (self connection: OPErdTotalTransitionController from: attributeController))
		description: 'Regular entity must reject total transition from attribute'.

	self
		assert: (controller canBeTargetFor: (self connection: OPErdInheritanceTransitionController from: otherEntityController))
		description: 'Regular entity should accept inheritance transition from another entity'.
	self
		deny: (controller canBeTargetFor: (self connection: OPErdInheritanceTransitionController from: controller))
		description: 'Regular entity must reject inheritance self-loop'.
	self
		deny: (controller canBeTargetFor: (self connection: OPErdInheritanceTransitionController from: regularRelationController))
		description: 'Regular entity must reject inheritance transition from relation'.
	self
		deny: (controller canBeTargetFor: attributeController)
		description: 'Regular entity must reject non-transition controller as target'.

	weakViaFactoryController := self showNewModelInDiagram: ((OPErdEntity named: 'Item')
			                             beWeak;
			                             yourself).
	self
		assert: (weakViaFactoryController canBeTargetFor: (self connection: OPErdTransitionController from: attributeController))
		description: 'Weak entity via factory controller should accept regular transition from attribute'.
	self
		deny: (weakViaFactoryController canBeTargetFor: (self connection: OPErdTransitionController from: regularRelationController))
		description: 'Weak entity via factory controller must reject regular transition from relation'
]

{ #category : 'tests' }
OPErdEntityControllerTest >> testEntityShapePreservesHorizontalResizeAndSyncsWeakBorder [

	| canvas entityModel entityShape weakBorderShape |
	canvas := RSCanvas new.
	entityModel := (OPErdEntity named: 'OrderLineItem')
		               beWeak;
		               yourself.
	entityShape := OPErdEntityShape forModelElement: entityModel.
	entityShape renderIn: canvas.

	entityShape roassalShape extent: 200 @ 50.
	weakBorderShape := entityShape attachedShapes second.

	self assert: entityShape roassalShape extent equals: 200 @ 50.
	self assert: weakBorderShape extent equals: 193 @ 43
]

{ #category : 'tests' }
OPErdEntityControllerTest >> testUnhookDiagramElementResetsAdornmentCreationBlock [

	| shape builder |
	diagramController model add: model.
	controller := diagramController showWithoutDependentInDiagramModel: model.
	shape := controller diagramElement.

	controller unhookDiagramElement.
	builder := OPRSAdornmentBuilder new.
	(shape instVarNamed: #adornmentCreationBlock) value: builder.
	self assertEmpty: (builder instVarNamed: #adornments).

	controller diagramElement: OPNoShape instance.
	controller unhookDiagramElement.
	self deny: controller diagramElement exists description: 'Unhooking with OPNoShape must leave diagramElement non-existent'
]

{ #category : 'tests' }
OPErdEntityControllerTest >> testWeakEntityViaFactoryControllerMatchesWeakConnectionRules [

	| otherEntityController regularRelationController identifyingRelationController attributeController extensionController weakViaFactoryController |
	self prepareToShow.
	otherEntityController := self showNewModelInDiagram: (OPErdEntity named: 'Order').
	regularRelationController := self showNewModelInDiagram: (OPErdRelation named: 'places').
	identifyingRelationController := self showNewModelInDiagram: ((OPErdRelation named: 'contains')
			                                  beIdentifying;
			                                  yourself).
	attributeController := self showNewModelInDiagram: (OPErdAttribute named: 'name').
	extensionController := self showNewModelInDiagram: (OPErdExtensions named: 'ISA').
	weakViaFactoryController := self showNewModelInDiagram: ((OPErdEntity named: 'Item')
			                             beWeak;
			                             yourself).

	self assert: weakViaFactoryController class identicalTo: OPErdEntityController.
	self
		assert:
		(weakViaFactoryController canBeTargetFor: (self connection: OPErdTotalTransitionController from: identifyingRelationController))
		description: 'Reopened weak entity must accept total transition from identifying relation'.
	self
		assert:
		(weakViaFactoryController canBeTargetFor: (self connection: OPErdTotalTransitionController from: regularRelationController))
		description: 'Reopened weak entity must accept total transition from regular relation'.
	self
		assert: (weakViaFactoryController canBeTargetFor: (self connection: OPErdTotalTransitionController from: extensionController))
		description: 'Reopened weak entity must accept total transition from extension'.
	self
		assert:
		(weakViaFactoryController canBeTargetFor: (self connection: OPErdInheritanceTransitionController from: otherEntityController))
		description: 'Reopened weak entity must accept inheritance transition from another entity'.
	self
		deny:
		(weakViaFactoryController canBeTargetFor: (self connection: OPErdInheritanceTransitionController from: weakViaFactoryController))
		description: 'Reopened weak entity must reject inheritance self-loop'.
	self
		deny:
		(weakViaFactoryController canBeTargetFor: (self connection: OPErdInheritanceTransitionController from: attributeController))
		description: 'Reopened weak entity must reject inheritance transition from attribute'.
	self
		deny:
		(weakViaFactoryController canBeTargetFor: (self connection: OPErdInheritanceTransitionController from: extensionController))
		description: 'Reopened weak entity must reject inheritance transition from extension'.

	controller model beWeak.
	self
		assert: (controller canBeTargetFor: (self connection: OPErdTotalTransitionController from: identifyingRelationController))
		description: 'Entity toggled to weak must immediately accept total transition from identifying relation'
]
