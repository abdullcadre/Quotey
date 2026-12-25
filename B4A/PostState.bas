B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.7
@EndOfDesignText@
'Everything that describes the current post. Saved between sessions.
Sub Class_Globals
	Private Const STATE_FILE As String = "state.map"
	Public Message As String
	Public DisplayName As String
	Public Handle As String
	Public Verified As Boolean
	Public PostStyle As Int '0 = post, 1 = quote, 2 = poster
	Public FontIndex As Int
	Public TextAlign As Int '0 = left, 1 = center, 2 = right
	Public TextTone As Int '0 = automatic, 1 = white, 2 = black
	Public TextSize As Int 'pixels in the exported image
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
	Message = m.GetDefault("message", Ui.T("As grandes ideias começam com uma frase simples.", "Great ideas start with one simple sentence."))
	DisplayName = m.GetDefault("name", "Abdul Cadre")
	Handle = m.GetDefault("handle", "@abdullcadre")
	Verified = m.GetDefault("verified", True)
	PostStyle = m.GetDefault("style", 0)
	FontIndex = m.GetDefault("font", 0)
	TextAlign = m.GetDefault("align", 0)
	TextTone = m.GetDefault("tone", 0)
	TextSize = m.GetDefault("textsize", 48)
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

Public Sub Save
	Dim m As Map
	m.Initialize
	m.Put("message", Message)
	m.Put("name", DisplayName)
	m.Put("handle", Handle)
	m.Put("verified", Verified)
	m.Put("style", PostStyle)
	m.Put("font", FontIndex)
	m.Put("align", TextAlign)
	m.Put("tone", TextTone)
	m.Put("textsize", TextSize)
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
	File.WriteMap(File.DirInternal, STATE_FILE, m)
End Sub
