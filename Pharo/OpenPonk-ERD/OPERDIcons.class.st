"
An icon utility provider that delivers icons for Entity-Relationship Diagram elements, palettes, and menus.
"
Class {
	#name : 'OPERDIcons',
	#superclass : 'OPIcons',
	#category : 'OpenPonk-ERD-Icons',
	#package : 'OpenPonk-ERD',
	#tag : 'Icons'
}

{ #category : 'private - contents' }
OPERDIcons class >> opErdAttributeContents [
	"Private - Method generated with the content of the file File @ /home/peter/prog/dynacase/icons/dcFsmTransition.png"

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAPCAYAAACFgM0XAAAAsElEQVQ4T2NkIANERET8B2lbsWIFWDeQD6aBfEZSjSNaA8hSkIXl5eUMnZ2dWPXB1IAcRKxjiHHAf1IMhIVAXV39/7NnzzBs3boVrx2EHAAKakJqCIU6XjPwGU4Ny2GOw2kWvrik1OcoIQNNHxhm4rKEmr7HGwqjDhi0aQAUb9RMB6TlAqTkSw1HkF0OwFMvOSVhamrq/9mzZ4PMoKgkhAcGMeU8MWrQi02yChtq1oYA7yFbELAAUOYAAAAASUVORK5CYII='
]

{ #category : 'accessing - icons' }
OPERDIcons class >> opErdAttributeIcon [

	^ self iconAt: #opErdAttributeIcon fromContents: self opErdAttributeContents
]

{ #category : 'private - contents' }
OPERDIcons class >> opErdConnectionContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAQklEQVR4XmMYEmA5EP+H0mRr/k+uIf+xYJI0MyOxGbCwCTqdAYcBy4mxnRQ+TsBIqgZiXTTEDLAh1oD/eLDN4M1pABH9IkmY1sVPAAAAAElFTkSuQmCC'
]

{ #category : 'accessing - icons' }
OPERDIcons class >> opErdConnectionIcon [

	^ self iconAt: #opErdConnectionIcon fromContents: self opErdConnectionContents
]

{ #category : 'accessing - icons' }
OPERDIcons class >> opErdCustomStateIcon [
	"Answers the icon for custom extension state."

	^ self iconAt: #opErdCustomStateIcon fromContents: self opErdCustomStateIconContents
]

{ #category : 'private - contents' }
OPERDIcons class >> opErdCustomStateIconContents [
	"Answers base64 encoded PNG data for custom extension state."

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAABmJLR0QA/wD/AP+gvaeTAAAA
CXBIWXMAAAsTAAALEwEAmpwYAAAAB3RJTUUH3gwREQMGFh81tQAAABl0RVh0Q29tbWVudABD
cmVhdGVkIHdpdGggR0lNUFeBDhcAAACSSURBVDjLrdO9DcJADIbhR4QG6QbJEvQZAIpscHuk
YpX02SEFy6SlCY1pgBDy80purE/32WebTxJqdBgiusglM9QY0SOjjMiRG0PzlSYE+YdBDk0z
5VyZp3qvJP3hPFVJern3ltOjLnBDi/vCB464ijGVKyooMRxspMAZjxUtXHDa/Im7jHHzIu2y
yrsc06pzfgKTTTJXZ7zJ7gAAAABJRU5ErkJggg=='
]

{ #category : 'private - contents' }
OPERDIcons class >> opErdDerivedAttributeContents [
	"Private - Method generated with the content of the file File @ /home/peter/prog/dynacase/icons/dcFsmTransition.png"

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAPCAYAAACFgM0XAAAAeElEQVQ4T2NkIA/8B2pjRNOKTYyg6eiGENQAVIDPIpIdQY4DiHEk0WoIOYBkH2GxGa8Z+BxADcth7sFpFlYHRERE/F+xYgWh0CE6mEEKcZlJVUtIchFU8agDBnUaGLhcgJSYqOEIsssBchI1yXrIyQWDoi6gWm0IAANOIBCnwFUxAAAAAElFTkSuQmCC'
]

{ #category : 'accessing - icons' }
OPERDIcons class >> opErdDerivedAttributeIcon [

	^ self iconAt: #opErdDerivedAttributeIcon fromContents: self opErdDerivedAttributeContents
]

{ #category : 'accessing - icons' }
OPERDIcons class >> opErdDiagramIcon [

	^ self iconAt: #opErdDiagramIcon fromContents: self opErdDiagramIconContents
]

{ #category : 'private - contents' }
OPERDIcons class >> opErdDiagramIconContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAQ0lEQVR4XmNAAjZA/J8IbMOAA4AklzPgB8uh6nAawEDAdgZiDCAECBpgg0SjY4IGjPwwGPlhgDejoGU4vJJk50ayAAADUkpKKuSg2AAAAABJRU5ErkJggg=='
]

{ #category : 'private - contents' }
OPERDIcons class >> opErdDisjointExtensionContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAiElEQVR4Xq1TwQ3AIAhkMAdwBTdgwe7QdZyAokHSNAWsleQ+xDs4QHiJxCiMg1EFh+QSBNEeEONk4C2PkiNPZJDRKYCWyCBniCM/RWYqk9dJEX/wQQCE07h9wrgggMLta/KGSoaAcqtTNTkdKNeyEAmoBWuIkQUd4swaw4P6dUhbTnnLZ1r6zhdq/0BcNEqiHwAAAABJRU5ErkJggg=='
]

{ #category : 'accessing - icons' }
OPERDIcons class >> opErdDisjointExtensionIcon [

	^ self iconAt: #opErdDisjointExtensionIcon fromContents: self opErdDisjointExtensionContents
]

{ #category : 'private - contents' }
OPERDIcons class >> opErdEntityContents [
	"Private - Method generated with the content of the file File @ /home/peter/prog/dynacase/icons/dcFsmTransition.png"

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAPCAYAAACFgM0XAAAAO0lEQVQ4T2NkwAT/sYhRW4gRZiCcgWQDyAHYxKnlCBTzRx0wGgKjITAaAqMhMBoCuEKAWhUPLnPg9gIAGQ0cENSO07kAAAAASUVORK5CYII='
]

{ #category : 'accessing - icons' }
OPERDIcons class >> opErdEntityIcon [

	^ self iconAt: #opErdEntityIcon fromContents: self opErdEntityContents
]

{ #category : 'private - contents' }
OPERDIcons class >> opErdIdentifyingRelationContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAAB8AAAAPCAYAAAAceBSiAAAAUElEQVR4XmOgEPyHYroCdEvp4ghCltDEEdgM/Y+Gqe4IUgymiiOYKDSIbL3UDEKyzPpPpBgxlpNlzoAE+4AnuEGT1QZFITMoitdBUbFQBQAATMZPs2A6jLMAAAAASUVORK5CYII='
]

{ #category : 'accessing - icons' }
OPERDIcons class >> opErdIdentifyingRelationIcon [

	^ self iconAt: #opErdIdentifyingRelationIcon fromContents: self opErdIdentifyingRelationContents
]

{ #category : 'private - contents' }
OPERDIcons class >> opErdInheritanceConnectionContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAATElEQVR4XmMYEmA5EP+H0mRr/k+uIf+xYJI0MyOxGbCwCTqdAYcBy4mxnRQ+QYP+k6oRBGxwGGBDNwOQDflPjmZcMUJSoiErAdEXAAC41CzWHMsf5QAAAABJRU5ErkJggg=='
]

{ #category : 'accessing - icons' }
OPERDIcons class >> opErdInheritanceConnectionIcon [

	^ self iconAt: #opErdInheritanceConnectionIcon fromContents: self opErdInheritanceConnectionContents
]

{ #category : 'private - contents' }
OPERDIcons class >> opErdKeyAttributeContents [
	"Private - Method generated with the content of the file File @ /home/peter/prog/dynacase/icons/dcFsmTransition.png"

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAPCAYAAACFgM0XAAAAwElEQVQ4T2NkIANERET8B2lbsWIFWDeQD6aBfEZSjSNaA8hSkIXl5eUMnZ2dWPXB1IAcRKxjiHHAf1IMhIVAXV39/7NnzzBs3boVrx2EHAAKakJqCIU6XjNwGi4vL///4cOHlFoOcxxOR+CLS2pZDkuooDSEYSYuS6gR9OhRg9XMUQcM2jQAij/kOAOXfGQAmAdJywVIFlEjMZJXDiA7gpySMDU19f/s2bNBxlBUEsLdQUw5T4wa9Ggkq7ChZm0IAJV6XxBD0g9oAAAAAElFTkSuQmCC'
]

{ #category : 'accessing - icons' }
OPERDIcons class >> opErdKeyAttributeIcon [

	^ self iconAt: #opErdKeyAttributeIcon fromContents: self opErdKeyAttributeContents
]

{ #category : 'private - contents' }
OPERDIcons class >> opErdMultivaluedAttributeContents [
	"Private - Method generated with the content of the file File @ /home/peter/prog/dynacase/icons/dcFsmTransition.png"

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAPCAYAAACFgM0XAAAA4UlEQVQ4T81VwQ3DIAxMxJJZgEf+jZghSv88WIAlkYtRQDTBYFDVlk9EsM/nszHzNLCWZQF0s9YGb78PX7+fe+HYDhgUAyqlpn3fi37RBglxyXAIQAUwKOHXDSeSKZ3lKrUIYIBkk4EG2WOW1P8z0BvGtUQ1ArkjmSlR86s9SaJIYF1X0FqHMyEEOOdaSlG9lwKfKt1wKODk+Ng2eB7HEIFL0KIKLQLV+jGvXMQYIoDNhtfvuwpwpOvMnkzkP29Blt1P50DkMTQJpZRgjClOyZ5JmGw5c55j0zMJyT775Gv4AoAxkxDFp3QrAAAAAElFTkSuQmCC'
]

{ #category : 'accessing - icons' }
OPERDIcons class >> opErdMultivaluedAttributeIcon [

	^ self iconAt: #opErdMultivaluedAttributeIcon fromContents: self opErdMultivaluedAttributeContents
]

{ #category : 'private - contents' }
OPERDIcons class >> opErdOverlappingExtensionContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAgklEQVR4Xq1TwQ0AIQhzMAdwBTdgMydwB9dxAo8zJfEManLYpJ/GFhR0CjwzMjOzghmadwe8BxqzMGnQCVrbhYiZNgVoFSLm4M4Ic8iqsuhaxU8nEffTzAnUQgq8/YVJMfuDRvD2MY2QyjOkkxH1SoD5CuZHNI/RvEhXVvnKZ/r1nR+26EthgMoUdAAAAABJRU5ErkJggg=='
]

{ #category : 'accessing - icons' }
OPERDIcons class >> opErdOverlappingExtensionIcon [

	^ self iconAt: #opErdOverlappingExtensionIcon fromContents: self opErdOverlappingExtensionContents
]

{ #category : 'private - contents' }
OPERDIcons class >> opErdRelationContents [
	"Private - Method generated with the content of the file File @ /home/peter/prog/dynacase/icons/dcFsmTransition.png"

	^ 'iVBORw0KGgoAAAANSUhEUgAAAB8AAAAPCAYAAAAceBSiAAAAf0lEQVQ4T82USw6AIAxE5f6HVkh0QVOZTzWBbdN50x/tqL3zTm+OjJXUQRFqmVDhCILiU4NYuCSadCadCoKr0AhZ5r/Bq1DKRIR/DV2ayCofBtA4nMsaOZP2Vm2nZiWUbS1c1QS1O+pskSiKW58M6oQEfcTUypEJYR3+OynKxAWsDhoQGgBB5QAAAABJRU5ErkJggg=='
]

{ #category : 'accessing - icons' }
OPERDIcons class >> opErdRelationIcon [

	^ self iconAt: #opErdRelationIcon fromContents: self opErdRelationContents
]

{ #category : 'private - contents' }
OPERDIcons class >> opErdTotalConnectionContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAS0lEQVR4XmMYEmA5EP+H0mRr/k+uIf+xYJI0MyNpQqeJcjoDDno5MbYz4LGZaK8wkup0fK4ZGANsSDHgPx5MkRcYqOGC/1DvUB8AALpRMjlBJid1AAAAAElFTkSuQmCC'
]

{ #category : 'accessing - icons' }
OPERDIcons class >> opErdTotalConnectionIcon [

	^ self iconAt: #opErdTotalConnectionIcon fromContents: self opErdTotalConnectionContents
]

{ #category : 'private - contents' }
OPERDIcons class >> opErdUnionExtensionContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAjklEQVR4Xq2T0Q3AIAhEGYwBXMENWNAduo4TUDRoTAPaWknuh/SeBU8wCkVRlERZlbSHsKjyAYsuEQ190h7PIM1MkwPIgzRzgHWFJ8Q6mQ0je38SdT74AAD1FG/dMG0ASL31mmAD0L0eAI0lmwBrBBwg6FxdH8Fa4gjxwtOX+CZAy0D9CtKRKB95TFvP+QZdQ0JLGxA8ogAAAABJRU5ErkJggg=='
]

{ #category : 'accessing - icons' }
OPERDIcons class >> opErdUnionExtensionIcon [

	^ self iconAt: #opErdUnionExtensionIcon fromContents: self opErdUnionExtensionContents
]

{ #category : 'private - contents' }
OPERDIcons class >> opErdWeakEntityContents [
	"Private - Method generated with the content of the file File @ /home/peter/prog/dynacase/icons/dcFsmTransition.png"

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAPCAYAAACFgM0XAAAAUklEQVQ4T2NkwAT/sYhRW4gRZiCcgWQDyAHYxKnlCBTz8TmAFiEBso8kB1AzJGAWjzpgNARGQ2A0BEgKAWoVv8hFP9EOoLblMPOIcgCtLMeoBAG8gjAQEIzL/wAAAABJRU5ErkJggg=='
]

{ #category : 'accessing - icons' }
OPERDIcons class >> opErdWeakEntityIcon [

	^ self iconAt: #opErdWeakEntityIcon fromContents: self opErdWeakEntityContents
]
