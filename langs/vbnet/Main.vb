Imports System
Imports System.Numerics
Imports System.Security.Cryptography
Imports System.Text
Imports System.Linq

Module Program
    Function Rot13(s As String) As String
        Return New String(s.Select(Function(c)
            If c >= "A"c AndAlso c <= "Z"c Then Return ChrW(AscW("A"c) + (AscW(c) - AscW("A"c) + 13) Mod 26)
            If c >= "a"c AndAlso c <= "z"c Then Return ChrW(AscW("a"c) + (AscW(c) - AscW("a"c) + 13) Mod 26)
            Return c
        End Function).ToArray())
    End Function
    Function IsPrime(n As Long) As Boolean
        If n < 2 Then Return False
        If n < 4 Then Return True
        If n Mod 2 = 0 Then Return False
        Dim i As Long = 3
        While i * i <= n
            If n Mod i = 0 Then Return False
            i += 2
        End While
        Return True
    End Function
    Sub Main()
        Dim line As String = Console.ReadLine()
        If line Is Nothing Then Return
        Dim i As Integer = line.IndexOf(" "c)
        Dim op As String = If(i < 0, line, line.Substring(0, i))
        Dim arg As String = If(i < 0, "", line.Substring(i + 1))
        Dim r As String
        Select Case op
            Case "echo" : r = arg
            Case "upper" : r = arg.ToUpperInvariant()
            Case "lower" : r = arg.ToLowerInvariant()
            Case "reverse" : r = New String(arg.Reverse().ToArray())
            Case "palindrome" : r = If(arg.SequenceEqual(arg.Reverse()), "true", "false")
            Case "rot13" : r = Rot13(arg)
            Case "words" : r = arg.Split(New Char() {" "c, ControlChars.Tab}, StringSplitOptions.RemoveEmptyEntries).Length.ToString()
            Case "fib"
                Dim n As Integer = Integer.Parse(arg)
                Dim a As BigInteger = 0, b As BigInteger = 1
                For k As Integer = 1 To n
                    Dim t = a : a = b : b = t + b
                Next
                r = a.ToString()
            Case "prime" : r = If(IsPrime(Long.Parse(arg)), "true", "false")
            Case "fact"
                Dim n As Integer = Integer.Parse(arg)
                Dim x As BigInteger = 1
                For k As Integer = 2 To n : x *= k : Next
                r = x.ToString()
            Case "sum" : r = arg.Split(","c).Sum(Function(p) Long.Parse(p.Trim())).ToString()
            Case "sort" : r = String.Join(",", arg.Split(","c).Select(Function(p) Integer.Parse(p.Trim())).OrderBy(Function(x) x))
            Case "b64" : r = Convert.ToBase64String(Encoding.UTF8.GetBytes(arg))
            Case "sha256" : r = BitConverter.ToString(SHA256.HashData(Encoding.UTF8.GetBytes(arg))).Replace("-", "").ToLowerInvariant()
            Case Else : r = "ERROR: unknown op"
        End Select
        Console.WriteLine(r)
    End Sub
End Module
