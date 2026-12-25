B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=14.2
@EndOfDesignText@
'Highlighted words are kept in the message between asterisks, as in WhatsApp: a *highlighted* word.
'Parsed text has one mark for each character: 1 = highlighted, 0 = normal.
Sub Process_Globals
	Private Const PUNCTUATION As String = ".,;:!?)]}"
End Sub

'Returns the text without the asterisks, and its marks.
Public Sub Parse (Text As String) As String()
	Dim plain As StringBuilder
	Dim marks As StringBuilder
	plain.Initialize
	marks.Initialize
	Dim on As Boolean = False
	Dim i As Int = 0
	Do While i < Text.Length
		Dim c As String = Text.SubString2(i, i + 1)
		If c = "*" And on Then
			on = False
		Else If c = "*" And Opens(Text, i) Then
			on = True
		Else
			plain.Append(c)
			If on Then marks.Append("1") Else marks.Append("0")
		End If
		i = i + 1
	Loop
	Return Array As String(plain.ToString, marks.ToString)
End Sub

'An asterisk only opens a highlight when there is another one to close it in the same line.
Private Sub Opens (Text As String, Position As Int) As Boolean
	Dim last As Int = Text.IndexOf2("*", Position + 1)
	If last < Position + 2 Then Return False
	Dim inside As String = Text.SubString2(Position + 1, last)
	If inside.Contains(CRLF) Then Return False
	Return Not(inside.StartsWith(" ")) And Not(inside.EndsWith(" "))
End Sub

'Puts the asterisks back.
Public Sub Build (Plain As String, Marks As String) As String
	Dim res As StringBuilder
	res.Initialize
	Dim on As Boolean = False
	For i = 0 To Plain.Length - 1
		Dim marked As Boolean = (Marks.SubString2(i, i + 1) = "1")
		If marked <> on Then
			res.Append("*")
			on = marked
		End If
		res.Append(Plain.SubString2(i, i + 1))
	Next
	If on Then res.Append("*")
	Return res.ToString
End Sub

'Start and end of each word, without the punctuation at its end.
Private Sub WordRanges (Plain As String) As List
	Dim res As List
	res.Initialize
	Dim start As Int = -1
	For i = 0 To Plain.Length
		Dim gap As Boolean = True
		If i < Plain.Length Then gap = IsGap(Plain.SubString2(i, i + 1))
		If gap And start >= 0 Then
			Dim last As Int = i
			Do While last > start + 1 And PUNCTUATION.Contains(Plain.SubString2(last - 1, last))
				last = last - 1
			Loop
			res.Add(Array As Int(start, last))
			start = -1
		Else If gap = False And start < 0 Then
			start = i
		End If
	Next
	Return res
End Sub

Private Sub IsGap (Character As String) As Boolean
	Return Character = " " Or Character = CRLF Or Character = TAB
End Sub

'The words of the message, for choosing which ones to highlight.
Public Sub Words (Text As String) As List
	Dim parsed() As String = Parse(Text)
	Dim res As List
	res.Initialize
	For Each range() As Int In WordRanges(parsed(0))
		res.Add(parsed(0).SubString2(range(0), range(1)))
	Next
	Return res
End Sub

Public Sub IsWordOn (Text As String, Index As Int) As Boolean
	Dim parsed() As String = Parse(Text)
	Dim ranges As List = WordRanges(parsed(0))
	If Index >= ranges.Size Then Return False
	Dim range() As Int = ranges.Get(Index)
	Return parsed(1).SubString2(range(0), range(1)).Contains("0") = False
End Sub

Public Sub ToggleWord (Text As String, Index As Int) As String
	Dim parsed() As String = Parse(Text)
	Dim ranges As List = WordRanges(parsed(0))
	If Index >= ranges.Size Then Return Text
	Dim range() As Int = ranges.Get(Index)
	Return SetMarks(parsed, range(0), range(1))
End Sub

'Turns the words touched by the selection on or off. Start and Length refer to the text with asterisks.
Public Sub ToggleSelection (Text As String, Start As Int, Length As Int) As String
	Dim parsed() As String = Parse(Text)
	'positions without the asterisks that come before
	Dim first As Int = PlainPosition(Text, Start)
	Dim last As Int = PlainPosition(Text, Start + Length)
	Dim rangeStart As Int = -1
	Dim rangeEnd As Int = -1
	For Each range() As Int In WordRanges(parsed(0))
		If range(1) >= first And range(0) <= last Then
			'a selection that only reaches the edge of a word does not include it
			If Length = 0 Or (range(1) > first And range(0) < last) Then
				If rangeStart < 0 Then rangeStart = range(0)
				rangeEnd = range(1)
				If Length = 0 Then Exit
			End If
		End If
	Next
	If rangeStart < 0 Then Return Text
	Return SetMarks(parsed, rangeStart, rangeEnd)
End Sub

Private Sub PlainPosition (Text As String, Position As Int) As Int
	Dim on As Boolean = False
	Dim count As Int = 0
	For i = 0 To Min(Position, Text.Length) - 1
		Dim c As String = Text.SubString2(i, i + 1)
		If c = "*" And on Then
			on = False
		Else If c = "*" And Opens(Text, i) Then
			on = True
		Else
			count = count + 1
		End If
	Next
	Return count
End Sub

'Marks the range, or clears it when all of it was already marked. Highlights never start or end in a space.
Private Sub SetMarks (Parsed() As String, First As Int, Last As Int) As String
	Dim plain As String = Parsed(0)
	Dim marks As String = Parsed(1)
	Dim value As String = "0"
	If marks.SubString2(First, Last).Contains("0") Then value = "1"
	Dim changed As StringBuilder
	changed.Initialize
	changed.Append(marks.SubString2(0, First))
	For i = First To Last - 1
		changed.Append(value)
	Next
	changed.Append(marks.SubString(Last))
	marks = changed.ToString
	Dim clean As StringBuilder
	clean.Initialize
	For i = 0 To plain.Length - 1
		Dim mark As String = marks.SubString2(i, i + 1)
		If IsGap(plain.SubString2(i, i + 1)) Then
			mark = "0"
			If plain.SubString2(i, i + 1) = " " And i > 0 And i < plain.Length - 1 Then
				If marks.SubString2(i - 1, i) = "1" And marks.SubString2(i + 1, i + 2) = "1" Then mark = "1"
			End If
		End If
		clean.Append(mark)
	Next
	Return Build(plain, clean.ToString)
End Sub
