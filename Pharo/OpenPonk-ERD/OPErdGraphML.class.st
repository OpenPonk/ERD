"
Handles the import and export of Entity-Relationship Diagrams to and from GraphML format, including coordinate mapping for nodes.
"
Class {
	#name : 'OPErdGraphML',
	#superclass : 'Object',
	#instVars : [
		'xPositions',
		'yPositions'
	],
	#category : 'OpenPonk-ERD-Serialization',
	#package : 'OpenPonk-ERD',
	#tag : 'Serialization'
}

{ #category : 'exporting' }
OPErdGraphML class >> exportPackage: aModel [
	| baseName |
	baseName := (aModel respondsTo: #name)
		ifTrue: [ aModel name ]
		ifFalse: [ nil ].
	(baseName isNil or: [ baseName trimBoth isEmpty ]) ifTrue: [ baseName := 'export' ].
	OPExportFileDialog
		exportBlock: [ self new export: aModel ]
		defaultFileName: (FileNameSanitizer sanitize: baseName trimBoth) , '.graphml'
		extensions: #( graphml xml )
		named: 'GraphML files'
		title: 'Choose a GraphML file to export to'
]

{ #category : 'importing' }
OPErdGraphML class >> importFile: aFile intoModel: aModel inEditor: anEditor [

	| importer parsedModel oldElements |
	importer := self new.
	parsedModel := [ importer parseModelFrom: aFile ]
		               on: Error
		               do: [ :error |
				               UIManager default abort: 'Failed to import GraphML: ' , error messageText.
				               ^ self ].
	(aModel elements isNotEmpty and: [
			 (UIManager default
				  confirm: 'Importing GraphML will replace the current model''s contents. Continue?'
				  label: 'Import from GraphML') not ]) ifTrue: [ ^ self ].
	oldElements := aModel elements copy.
	importer replaceModel: aModel withParsedModel: parsedModel.
	importer updateModelAfterImport: anEditor removingViewModelsFor: oldElements.
	InformativeNotification signal: 'Imported from ' , aFile fullName
]

{ #category : 'importing' }
OPErdGraphML class >> importToModel: aModel inEditor: anEditor [
	"Imports GraphML model data into aModel and refreshes the diagram controller and layout in anEditor."

	(StOpenFilePresenter newApplication: OPApplication current)
		title: 'Choose a GraphML file to import from';
		okAction: [ :file | self importFile: file intoModel: aModel inEditor: anEditor ];
		extensions: #( graphml xml ) named: 'GraphML files';
		open
]

{ #category : 'importing' }
OPErdGraphML >> edgeForType: aType [

	aType = #regular ifTrue: [
			^ OPErdTransition new
				  beNormal;
				  yourself ].
	aType = #total ifTrue: [
			^ OPErdTransition new
				  beTotal;
				  yourself ].
	aType = #inheritance ifTrue: [
			^ OPErdTransition new
				  beInheritance;
				  yourself ].
	self error: 'Unknown ERD edge type: ' , aType asString
]

{ #category : 'exporting' }
OPErdGraphML >> export: aModel [
	^ (MustacheTemplate on: self template)
		value:
			{(#dateTime -> DateAndTime now truncated).
			(#model -> aModel).
			(#states
				->
					(aModel states
						collect: [ :each | 
							Dictionary
								with: #uuid -> each uuid
								with: #name -> each name
								with: #graphmlType -> each graphmlType ]))} asDictionary
]

{ #category : 'importing' }
OPErdGraphML >> import: aXml [

	^ self parseModelFrom: aXml
]

{ #category : 'importing' }
OPErdGraphML >> import: aXml into: aModel [

	| parsedModel |
	parsedModel := self parseModelFrom: aXml.
	^ self replaceModel: aModel withParsedModel: parsedModel
]

{ #category : 'initialization' }
OPErdGraphML >> initialize [

	super initialize.
	xPositions := Dictionary new.
	yPositions := Dictionary new
]

{ #category : 'importing' }
OPErdGraphML >> nodeForType: aType [

	aType = #derived ifTrue: [
			^ OPErdAttribute new
				  beDerived;
				  yourself ].
	aType = #multivalued ifTrue: [
			^ OPErdAttribute new
				  beMultivalued;
				  yourself ].
	aType = #key ifTrue: [
			^ OPErdAttribute new
				  beKey;
				  yourself ].
	aType = #regularAttribute ifTrue: [
			^ OPErdAttribute new
				  beNormal;
				  yourself ].
	aType = #weak ifTrue: [
			^ OPErdEntity new
				  beWeak;
				  yourself ].
	aType = #regularEntity ifTrue: [
			^ OPErdEntity new
				  beNormal;
				  yourself ].
	aType = #union ifTrue: [
			^ OPErdExtensions new
				  beUnion;
				  yourself ].
	aType = #overlapping ifTrue: [
			^ OPErdExtensions new
				  beOverlapping;
				  yourself ].
	aType = #disjoint ifTrue: [
			^ OPErdExtensions new
				  beDisjoint;
				  yourself ].
	aType = #regularExtensions ifTrue: [
			^ OPErdExtensions new
				  beNormal;
				  yourself ].
	aType = #identifying ifTrue: [
			^ OPErdRelation new
				  beIdentifying;
				  yourself ].
	aType = #regularRelation ifTrue: [
			^ OPErdRelation new
				  beNormal;
				  yourself ].
	self error: 'Unknown ERD node type: ' , aType asString
]

{ #category : 'importing' }
OPErdGraphML >> parseCoordinate: aString axis: anAxisName [

	| stream value |
	stream := aString trimBoth readStream.
	value := stream atEnd
		         ifTrue: [ nil ]
		         ifFalse: [ NumberParser parse: stream onError: [ nil ] ].
	(value isNil or: [ stream atEnd not ]) ifTrue: [
			self error: (String streamContents: [ :errorStream |
						 errorStream nextPutAll: 'Invalid '.
						 errorStream nextPutAll: anAxisName.
						 errorStream nextPutAll: ' coordinate in GraphML: '.
						 errorStream nextPutAll: aString asString ]) ].
	^ value
]

{ #category : 'importing' }
OPErdGraphML >> parseEdge: anEdgeElement into: parsedModel nodes: nodes [

	| edgeData edge |
	edgeData := (anEdgeElement / #data collect: [ :data | (data attributeAt: #key) -> data stringValue ]) asDictionary.
	edge := self edgeForType: (edgeData at: #'edge-type').
	edge
		uuid: (self parseUuid: (anEdgeElement attributeAt: #id) label: 'edge');
		name: (edgeData at: #name);
		source: (nodes at: (self parseUuid: (anEdgeElement attributeAt: #source) label: 'edge source'));
		target: (nodes at: (self parseUuid: (anEdgeElement attributeAt: #target) label: 'edge target')).
	parsedModel add: edge
]

{ #category : 'importing' }
OPErdGraphML >> parseModelFrom: aXml [

	| doc graphs graph graphData parsedModel nodes parsedPositions parsedXPositions parsedYPositions |
	doc := XMLDOMParser parse: aXml.
	graphs := doc root / #graph.
	graphs ifEmpty: [ self error: 'Missing <graph> element in GraphML' ].
	graph := graphs first.
	graphData := (graph / #data collect: [ :each | (each attributeAt: #key) -> each stringValue ]) asDictionary.
	parsedModel := OPErd new.
	parsedModel uuid: (self parseUuid: (graph attributeAt: #id) label: 'graph').
	parsedModel name: (graphData at: #name).
	nodes := Dictionary new.
	parsedPositions := Dictionary new.
	graph / #node do: [ :each |
			self
				parseNode: each
				into: parsedModel
				nodes: nodes
				positions: parsedPositions ].
	graph / #edge do: [ :each | self parseEdge: each into: parsedModel nodes: nodes ].
	parsedXPositions := Dictionary new.
	parsedYPositions := Dictionary new.
	parsedPositions keysAndValuesDo: [ :eachUuid :eachPoint |
			parsedXPositions at: eachUuid put: eachPoint x.
			parsedYPositions at: eachUuid put: eachPoint y ].
	xPositions := parsedXPositions.
	yPositions := parsedYPositions.
	^ parsedModel
]

{ #category : 'importing' }
OPErdGraphML >> parseNode: aNodeElement into: parsedModel nodes: nodes positions: parsedPositions [

	| nodeData nodeUuid node |
	nodeData := (aNodeElement / #data collect: [ :data | (data attributeAt: #key) -> data stringValue ]) asDictionary.
	nodeUuid := self parseUuid: (aNodeElement attributeAt: #id) label: 'node'.
	(nodes includesKey: nodeUuid) ifTrue: [ self error: 'Duplicate node UUID in GraphML: ' , nodeUuid asString ].
	node := self nodeForType: (nodeData at: #'node-type').
	node uuid: nodeUuid.
	node name: (nodeData at: #name).
	nodeData at: #xPosition ifPresent: [ :xValue |
			nodeData at: #yPosition ifPresent: [ :yValue |
					parsedPositions
						at: nodeUuid
						put: (self parseCoordinate: xValue axis: 'xPosition') @ (self parseCoordinate: yValue axis: 'yPosition') ] ].
	nodes at: nodeUuid put: node.
	parsedModel add: node
]

{ #category : 'importing' }
OPErdGraphML >> parseUuid: aString label: aLabel [

	(aString isNil or: [ aString isEmpty ]) ifTrue: [
			self error: (String streamContents: [ :stream |
						 stream nextPutAll: 'Missing '.
						 stream nextPutAll: aLabel.
						 stream nextPutAll: ' UUID in GraphML' ]) ].
	^ [ UUID fromString: aString ]
		  on: Error
		  do: [
				  self error: (String streamContents: [ :stream |
							   stream nextPutAll: 'Invalid '.
							   stream nextPutAll: aLabel.
							   stream nextPutAll: ' UUID in GraphML: '.
							   stream nextPutAll: aString asString ]) ]
]

{ #category : 'importing' }
OPErdGraphML >> replaceModel: aModel withParsedModel: parsedModel [

	| importedStates importedTransitions remappedXPositions remappedYPositions |
	importedStates := parsedModel states copy.
	importedTransitions := parsedModel transitions copy.
	remappedXPositions := Dictionary new.
	remappedYPositions := Dictionary new.
	importedStates do: [ :eachState |
			| oldUuid newUuid |
			oldUuid := eachState uuid.
			newUuid := UUID new.
			eachState unsubscribe: parsedModel.
			eachState uuid: newUuid.
			xPositions at: oldUuid ifPresent: [ :xValue |
					yPositions at: oldUuid ifPresent: [ :yValue |
							remappedXPositions at: newUuid put: xValue.
							remappedYPositions at: newUuid put: yValue ] ] ].
	importedTransitions do: [ :eachTransition |
			eachTransition unsubscribe: parsedModel.
			eachTransition uuid: UUID new ].
	xPositions := remappedXPositions.
	yPositions := remappedYPositions.
	aModel silentlyDo: [
			aModel removeAll.
			aModel name: parsedModel name.
			aModel addAll: importedStates.
			aModel addAll: importedTransitions ].
	aModel announce: (OPModelContentReplaced model: aModel).
	aModel changed.
	^ aModel
]

{ #category : 'accessing' }
OPErdGraphML >> template [
	^ '<?xml version="1.0" encoding="UTF-8"?>
<graphml
    xmlns="http://graphml.graphdrawing.org/xmlns"  
    xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
    xsi:schemaLocation="http://graphml.graphdrawing.org/xmlns
    http://graphml.graphdrawing.org/xmlns/1.0/graphml.xsd">

    <key id="name" attr.name="element name" attr.type="string" for="all" />
    <key id="generated" attr.name="generation datetime" attr.type="string" for="graph" />
    <key id="node-type" attr.name="node type" attr.type="string" for="node" />
    <key id="edge-type" attr.name="edge type" attr.type="string" for="edge" />

    <graph id="{{model.uuid}}" edgedefault="directed">
        <data key="name">{{model.name}}</data>
        <data key="generated">{{dateTime}}</data>
        {{# states }}
        <node id="{{uuid}}">
            <data key="name">{{name}}</data>
            <data key="node-type">{{graphmlType}}</data>
        </node>
        {{/ states }}
        {{# model.transitions }}
        <edge id="{{uuid}}" source="{{source.uuid}}" target="{{target.uuid}}">
            <data key="name">{{name}}</data>
            <data key="edge-type">{{graphmlType}}</data>
        </edge>
        {{/ model.transitions }}
    </graph>
</graphml>'
]

{ #category : 'importing' }
OPErdGraphML >> updateModelAfterImport: anEditor [

	self updateModelAfterImport: anEditor removingViewModelsFor: #(  )
]

{ #category : 'importing' }
OPErdGraphML >> updateModelAfterImport: anEditor removingViewModelsFor: oldElements [
	"Refreshes the project tree, shows imported diagram elements, and restores node positions or runs default layout."

	| diagramController projectController activeModel openDiagrams removedElements |
	diagramController := anEditor diagramController.
	projectController := diagramController projectController.
	activeModel := diagramController model.
	openDiagrams := IdentitySet new.
	removedElements := IdentitySet withAll: oldElements.

	projectController controllers
		select: [ :eachDiagramController | eachDiagramController model == activeModel ]
		thenDo: [ :eachDiagramController |
				| staleController |
				eachDiagramController deselectAll.
				eachDiagramController diagramElement ifExists: [ :activeDiagram | openDiagrams add: activeDiagram ].
				[
					staleController := eachDiagramController controllers
						                   detect: [ :eachController | eachController diagramElement isDiagramOnly not ]
						                   ifNone: [ nil ].
					staleController isNotNil ] whileTrue: [
						staleController model ifNotNil: [ :eachModelElement | removedElements add: eachModelElement ].
						staleController removeControllerAndDiagramElement ].
				eachDiagramController updateCanvas ].

	(projectController project diagramsOf: activeModel)
		reject: [ :eachDiagram | openDiagrams includes: eachDiagram ]
		thenDo: [ :eachClosedDiagram |
				| staleElement |
				[
					staleElement := eachClosedDiagram ownedElements
						                detect: [ :eachDiagramElement | eachDiagramElement isDiagramOnly not ]
						                ifNone: [ nil ].
					staleElement isNotNil ] whileTrue: [
						staleElement modelElement ifNotNil: [ :eachModelElement | removedElements add: eachModelElement ].
						staleElement remove ] ].

	removedElements do: [ :eachRemovedElement | projectController viewModelRegistry removeViewModelFor: eachRemovedElement ].

	anEditor workbench projectTree refresh.
	diagramController showAllElements.
	xPositions isNotEmpty
		ifTrue: [ self updateNodePositionsOf: anEditor ]
		ifFalse: [ diagramController layouter defaultLayout ].
	projectController undoManager clear
]

{ #category : 'importing' }
OPErdGraphML >> updateNodePositionsOf: anEditor [
	"Translates rendered diagram node shapes to the coordinates recorded during the last GraphML import."

	| diagramController |
	diagramController := anEditor diagramController.
	diagramController diagramElement ownedElements do: [ :eachElement |
			(eachElement isNode and: [ eachElement roassalShape isNotNil ]) ifTrue: [
					eachElement modelElement ifNotNil: [ :eachModelElement |
							xPositions at: eachModelElement uuid ifPresent: [ :xValue |
									yPositions at: eachModelElement uuid ifPresent: [ :yValue |
											eachElement roassalShape translateTo: xValue @ yValue.
											eachElement updateFromRender ] ] ] ] ].
	diagramController updateCanvas
]

{ #category : 'accessing' }
OPErdGraphML >> xPositions [

	^ xPositions
]

{ #category : 'accessing' }
OPErdGraphML >> yPositions [

	^ yPositions
]
