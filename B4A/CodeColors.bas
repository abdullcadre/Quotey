B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=14.2
@EndOfDesignText@
'Colours of the code style. Each character gets a mark:
'0 = normal, 2 = keyword, 3 = text, 4 = comment, 5 = number, 6 = function or tag.
Sub Process_Globals
	Private WordLists As Map
	Private InBlock As Boolean
End Sub

Public Sub Languages As String()
	Return Array As String("B4X", "JavaScript", "Python", "PHP", "Java", "C#", "SQL", "HTML")
End Sub

Private Sub KeywordsOf (Language As Int) As Map
	If WordLists.IsInitialized = False Then WordLists.Initialize
	If WordLists.ContainsKey(Language) Then Return WordLists.Get(Language)
	Dim words As String = ""
	Select Language
		Case 0
			words = "sub end if then else dim as for each to step next do while until loop select case return try catch public private type is in not and or mod true false null wait sleep exit continue const string int long float double boolean list map object"
		Case 1
			words = "const let var function return if else for while do switch case break continue new class extends import export from default async await try catch finally throw typeof instanceof in of this null undefined true false yield static"
		Case 2
			words = "def class return if elif else for while break continue import from as with try except finally raise lambda pass yield global nonlocal in is not and or None True False async await self del assert"
		Case 3
			words = "function return if else elseif for foreach while do switch case break continue class extends implements new public private protected static echo print require include use namespace as try catch finally throw null true false array fn const global"
		Case 4
			words = "public private protected static final class interface extends implements new return if else for while do switch case break continue try catch finally throw throws import package void int long float double boolean char byte short null true false this super abstract enum String var"
		Case 5
			words = "public private protected internal static readonly class interface struct enum new return if else for foreach in while do switch case break continue try catch finally throw using namespace void int long float double decimal bool char string object var null true false this base async await override virtual abstract get set"
		Case 6
			words = "select from where insert into values update set delete create table alter drop index join inner left right outer on group by order having limit as and or not null is in like between union all distinct primary key foreign references default int varchar text date count sum avg min max case when then else end"
		Case Else
			words = ""
	End Select
	Dim m As Map
	m.Initialize
	For Each w As String In Regex.Split(" ", words)
		m.Put(w, True)
	Next
	WordLists.Put(Language, m)
	Return m
End Sub

'Forgets a comment left open by another text.
Public Sub Start
	InBlock = False
End Sub

'Marks of one line. Lines must come in order, because comments can take several.
Public Sub MarksOf (Text As String, Language As Int) As String
	Dim res As StringBuilder
	res.Initialize
	Dim keywords As Map = KeywordsOf(Language)
	Dim anyCase As Boolean = (Language = 0 Or Language = 6)
	Dim blockStart As String = "/*"
	Dim blockEnd As String = "*/"
	If Language = 7 Then
		blockStart = "<!--"
		blockEnd = "-->"
	Else If Language = 0 Or Language = 2 Then
		blockStart = ""
	End If
	Dim n As Int = Text.Length
	Dim i As Int = 0
	Dim inTag As Boolean = False
	Do While i < n
		Dim c As String = Text.SubString2(i, i + 1)
		If InBlock Then
			Dim last As Int = Text.IndexOf2(blockEnd, i)
			If last < 0 Then
				Repeat(res, "4", n - i)
				i = n
			Else
				Repeat(res, "4", last + blockEnd.Length - i)
				i = last + blockEnd.Length
				InBlock = False
			End If
		Else If blockStart <> "" And StartsAt(Text, i, blockStart) Then
			InBlock = True
			Repeat(res, "4", blockStart.Length)
			i = i + blockStart.Length
		Else If IsLineComment(Text, i, Language) Then
			Repeat(res, "4", n - i)
			i = n
		Else If IsQuote(c, Language) And (Language <> 7 Or inTag) Then
			Dim q As Int = i + 1
			Do While q < n
				Dim ch As String = Text.SubString2(q, q + 1)
				If ch = "\" And Language <> 0 And Language <> 6 Then
					q = q + 1
				Else If ch = c Then
					Exit
				End If
				q = q + 1
			Loop
			q = Min(n, q + 1)
			Repeat(res, "3", q - i)
			i = q
		Else If Language = 7 And (c = "<" Or c = ">") Then
			inTag = (c = "<")
			res.Append("2")
			i = i + 1
		Else If IsDigit(c) Then
			Dim d As Int = i
			Do While d < n
				Dim dc As String = Text.SubString2(d, d + 1)
				If IsDigit(dc) = False And IsLetter(dc) = False And dc <> "." Then Exit
				d = d + 1
			Loop
			Repeat(res, IIf(Language = 7 And inTag = False, "0", "5"), d - i)
			i = d
		Else If IsLetter(c) Then
			Dim e As Int = i
			Do While e < n
				Dim ec As String = Text.SubString2(e, e + 1)
				If IsLetter(ec) = False And IsDigit(ec) = False Then Exit
				e = e + 1
			Loop
			Dim word As String = Text.SubString2(i, e)
			Dim key As String = word
			If anyCase Then key = word.ToLowerCase
			Dim mark As String = "0"
			If Language = 7 Then
				If inTag Then
					mark = "6"
					If i > 0 Then
						Dim before As String = Text.SubString2(i - 1, i)
						If before = "<" Or before = "/" Then mark = "2"
					End If
				End If
			Else If keywords.ContainsKey(key) Then
				mark = "2"
			Else If StartsAt(Text, e, "(") Then
				mark = "6"
			End If
			Repeat(res, mark, e - i)
			i = e
		Else
			res.Append("0")
			i = i + 1
		End If
	Loop
	Return res.ToString
End Sub

Private Sub Repeat (Target As StringBuilder, Mark As String, Count As Int)
	For i = 1 To Count
		Target.Append(Mark)
	Next
End Sub

Private Sub StartsAt (Text As String, Position As Int, Part As String) As Boolean
	If Position + Part.Length > Text.Length Then Return False
	Return Text.SubString2(Position, Position + Part.Length) = Part
End Sub

Private Sub IsLineComment (Text As String, Position As Int, Language As Int) As Boolean
	Select Language
		Case 0
			Return StartsAt(Text, Position, "'")
		Case 2
			Return StartsAt(Text, Position, "#")
		Case 3
			Return StartsAt(Text, Position, "//") Or StartsAt(Text, Position, "#")
		Case 6
			Return StartsAt(Text, Position, "--")
		Case 7
			Return False
	End Select
	Return StartsAt(Text, Position, "//")
End Sub

Private Sub IsQuote (Character As String, Language As Int) As Boolean
	If Character = QUOTE Then Return True
	If Language = 0 Then Return False
	If Character = "'" Then Return True
	Return Character = "`" And Language = 1
End Sub

Private Sub IsDigit (Character As String) As Boolean
	Return "0123456789".Contains(Character)
End Sub

Private Sub IsLetter (Character As String) As Boolean
	If Character = "_" Or Character = "$" Then Return True
	Return Character.ToLowerCase <> Character.ToUpperCase
End Sub

Public Sub ColorOf (Mark As String, DarkCard As Boolean) As Int
	If DarkCard Then
		Select Mark
			Case "2"
				Return 0xFFFF8A65
			Case "3"
				Return 0xFF9BE28B
			Case "4"
				Return 0xFF8B95A5
			Case "5"
				Return 0xFFFFC163
			Case "6"
				Return 0xFF7CC7FF
		End Select
		Return 0xFFF1F3F5
	End If
	Select Mark
		Case "2"
			Return 0xFFC02F12
		Case "3"
			Return 0xFF1B7A35
		Case "4"
			Return 0xFF6A7280
		Case "5"
			Return 0xFF945200
		Case "6"
			Return 0xFF1660B8
	End Select
	Return 0xFF24272C
End Sub
