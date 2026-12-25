B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Everything that describes the current post. Saved between sessions, in My posts and in each step of undo.
Sub Class_Globals
	Private Const STATE_FILE As String = "state.map"
	Public Const STYLE_POST As Int = 0
	Public Const STYLE_QUOTE As Int = 1
	Public Const STYLE_POSTER As Int = 2
	Public Const STYLE_CODE As Int = 3
	Public PostId As Long 'position in My posts, 0 while it is new
	Public Message As String 'highlighted words are between asterisks
	Public DisplayName As String
	Public Handle As String
	Public Verified As Boolean
	Public BadgeColor As Int 'index in Ui.BadgeColors
	Public PostStyle As Int
	Public FontIndex As Int
	Public TextAlign As Int '0 = left, 1 = center, 2 = right
	Public TextTone As Int '0 = automatic, 1 = white, 2 = black
	Public TextSize As Int 'pixels in the exported image
	Public HighlightKind As Int '0 = color, 1 = marker, 2 = underline, 3 = bold
	Public HighlightColor As Int 'index in Ui.HighlightColors
	Public CodeText As String
	Public CodeTitle As String
	Public CodeLanguage As Int 'index in CodeColors.Languages
	Public CodeSize As Int
	Public LineNumbers As Boolean
	Public CardColor As Int 'index in Ui.CardColors
	Public CardOpacity As Int '0-100
	Public CardRadius As Int 'pixels in the exported image
	Public CardX As Float 'card center, 0-1
	Public CardY As Float
	Public UsePhoto As Boolean
	Public Gradient As Int
	Public PhotoZoom As Int '100-400
	Public PhotoX As Float 'crop position, 0-1
	Public PhotoY As Float
	Public BlurLevel As Int '0-100
	Public Brightness As Int '-100 to 100
	Public FormatIndex As Int
End Sub

Public Sub Initialize
	Dim m As Map
	m.Initialize
	If File.Exists(File.DirInternal, STATE_FILE) Then
		Try
			m = File.ReadMap(File.DirInternal, STATE_FILE)
		Catch
			Log(LastException)
			m.Initialize
		End Try
	End If
	FromMap(m)
End Sub

'What is missing in the map gets its default value.
Public Sub FromMap (m As Map)
	PostId = m.GetDefault("postid", 0)
	Message = m.GetDefault("message", DefaultMessage)
	DisplayName = m.GetDefault("name", "Abdul Cadre")
	Handle = m.GetDefault("handle", "@abdullcadre")
	Verified = m.GetDefault("verified", True)
	BadgeColor = m.GetDefault("badgecolor", 0)
	PostStyle = m.GetDefault("style", 0)
	FontIndex = m.GetDefault("font", 0)
	TextAlign = m.GetDefault("align", 0)
	TextTone = m.GetDefault("tone", 0)
	TextSize = m.GetDefault("textsize", 48)
	HighlightKind = m.GetDefault("highlightkind", 0)
	HighlightColor = m.GetDefault("highlightcolor", 0)
	CodeText = m.GetDefault("code", DefaultCode)
	CodeTitle = m.GetDefault("codetitle", "Hello.bas")
	CodeLanguage = m.GetDefault("codelanguage", 0)
	CodeSize = m.GetDefault("codesize", 34)
	LineNumbers = m.GetDefault("linenumbers", True)
	CardColor = m.GetDefault("cardcolor", 0)
	CardOpacity = m.GetDefault("cardopacity", 92)
	CardRadius = m.GetDefault("cardradius", 36)
	CardX = m.GetDefault("cardx", 0.5)
	CardY = m.GetDefault("cardy", 0.5)
	UsePhoto = m.GetDefault("usephoto", False)
	Gradient = m.GetDefault("gradient", 0)
	PhotoZoom = m.GetDefault("photozoom", 100)
	PhotoX = m.GetDefault("photox", 0.5)
	PhotoY = m.GetDefault("photoy", 0.5)
	BlurLevel = m.GetDefault("blur", 0)
	Brightness = m.GetDefault("brightness", 0)
	FormatIndex = m.GetDefault("format", 0)
End Sub

Public Sub ToMap As Map
	Dim m As Map
	m.Initialize
	m.Put("postid", PostId)
	m.Put("message", Message)
	m.Put("name", DisplayName)
	m.Put("handle", Handle)
	m.Put("verified", Verified)
	m.Put("badgecolor", BadgeColor)
	m.Put("style", PostStyle)
	m.Put("font", FontIndex)
	m.Put("align", TextAlign)
	m.Put("tone", TextTone)
	m.Put("textsize", TextSize)
	m.Put("highlightkind", HighlightKind)
	m.Put("highlightcolor", HighlightColor)
	m.Put("code", CodeText)
	m.Put("codetitle", CodeTitle)
	m.Put("codelanguage", CodeLanguage)
	m.Put("codesize", CodeSize)
	m.Put("linenumbers", LineNumbers)
	m.Put("cardcolor", CardColor)
	m.Put("cardopacity", CardOpacity)
	m.Put("cardradius", CardRadius)
	m.Put("cardx", CardX)
	m.Put("cardy", CardY)
	m.Put("usephoto", UsePhoto)
	m.Put("gradient", Gradient)
	m.Put("photozoom", PhotoZoom)
	m.Put("photox", PhotoX)
	m.Put("photoy", PhotoY)
	m.Put("blur", BlurLevel)
	m.Put("brightness", Brightness)
	m.Put("format", FormatIndex)
	Return m
End Sub

Public Sub Save
	File.WriteMap(File.DirInternal, STATE_FILE, ToMap)
End Sub

'A new post keeps the author and the look, and starts with other words.
Public Sub StartNew
	PostId = 0
	Message = DefaultMessage
	CodeText = DefaultCode
	CodeTitle = "Hello.bas"
	CodeLanguage = 0
	CardX = 0.5
	CardY = 0.5
End Sub

Private Sub DefaultMessage As String
	Return Lang.T("Great ideas start with *one simple sentence*.")
End Sub

Private Sub DefaultCode As String
	Return "'Quotey" & CRLF & "Sub Greet(Name As String)" & CRLF & "    For i = 1 To 3" & CRLF & "        Log(" & QUOTE & "Hello, " & QUOTE & " & Name)" & CRLF & "    Next" & CRLF & "End Sub"
End Sub
