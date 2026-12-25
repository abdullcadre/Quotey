B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=14.2
@EndOfDesignText@
'Choices of the user: language, theme and what to do after saving.
Sub Process_Globals
	Private Const PREFS_FILE As String = "settings.map"
	Private Values As Map
End Sub

'Reads the choices and applies the language and the theme. The first time, both follow the phone.
Public Sub Load
	Values.Initialize
	If File.Exists(File.DirInternal, PREFS_FILE) Then
		Try
			Values = File.ReadMap(File.DirInternal, PREFS_FILE)
		Catch
			Log(LastException)
			Values.Initialize
		End Try
	End If
	Dim firstLanguage As String = "en"
	If PhoneLanguage = "pt" Then firstLanguage = "pt"
	Lang.SetLanguage(GetValue("language", firstLanguage))
	Dim firstTheme As String = "light"
	If PhoneIsDark Then firstTheme = "dark"
	Theme.Apply(GetValue("theme", firstTheme) = "dark")
End Sub

Public Sub GetValue (Key As String, DefaultValue As String) As String
	Return Values.GetDefault(Key, DefaultValue)
End Sub

Public Sub PutValue (Key As String, Value As String)
	Values.Put(Key, Value)
	File.WriteMap(File.DirInternal, PREFS_FILE, Values)
End Sub

Private Sub PhoneLanguage As String
	Dim jo As JavaObject
	jo.InitializeStatic("java.util.Locale")
	Return jo.RunMethodJO("getDefault", Null).RunMethod("getLanguage", Null)
End Sub

Private Sub PhoneIsDark As Boolean
	Dim jo As JavaObject
	jo.InitializeStatic("android.content.res.Resources")
	Dim config As JavaObject = jo.RunMethodJO("getSystem", Null).RunMethodJO("getConfiguration", Null)
	Dim mode As Int = config.GetField("uiMode")
	Return Bit.And(mode, 0x30) = 0x20
End Sub
