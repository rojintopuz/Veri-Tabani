Attribute VB_Name = "EczaneKurulum"
'=============================================================================
' Modul    : EczaneKurulum
' Aciklama : Eczane VTYS - Access kurulum makrosu (Soru 4 ve Soru 5)
'            1) eczane_access.sql  -> CREATE TABLE + CHECK + INSERT komutlarini
'               sirayla calistirir (ADO = ANSI-92 SQL, CHECK/CASCADE destekli).
'            2) eczane_s5_sorgular.sql -> 9 sorguyu KAYITLI SORGU olarak ekler.
' Kullanim : Iki .sql dosyasi bu .accdb ile AYNI klasorde olmali.
'            VBA penceresinde imleci EczaneKur icine koyup F5'e basin.
'=============================================================================
Option Compare Database
Option Explicit

Private Const adExecuteNoRecords As Long = 128

Public Sub EczaneKur()
    Dim yol As String, komutlar As Collection, k As Variant
    Dim cn As Object, basarili As Long, hatali As Long, rapor As String

    yol = CurrentProject.Path & "\eczane_access.sql"
    If Dir(yol) = "" Then
        MsgBox "Dosya bulunamadi:" & vbCrLf & yol, vbCritical, "Eczane kurulum"
        Exit Sub
    End If

    Set komutlar = KomutlaraBol(DosyaOku(yol))
    Set cn = CurrentProject.Connection

    For Each k In komutlar
        On Error Resume Next
        Err.Clear
        cn.Execute CStr(k), , adExecuteNoRecords
        If Err.Number <> 0 Then
            hatali = hatali + 1
            rapor = rapor & "HATA: " & Err.Description & vbCrLf & "   " & Left$(CStr(k), 120) & vbCrLf
        Else
            basarili = basarili + 1
        End If
        On Error GoTo 0
    Next k

    Dim sorguSayisi As Long
    sorguSayisi = SorgulariKaydet(CurrentProject.Path & "\eczane_s5_sorgular.sql")

    Application.RefreshDatabaseWindow
    Debug.Print String(70, "=")
    Debug.Print "Basarili komut: " & basarili & "   Hatali komut: " & hatali & "   Kayitli sorgu: " & sorguSayisi
    If hatali > 0 Then Debug.Print rapor

    MsgBox "Basarili komut: " & basarili & vbCrLf & _
           "Hatali komut: " & hatali & vbCrLf & _
           "Kayitli sorgu (S5): " & sorguSayisi & vbCrLf & vbCrLf & _
           IIf(hatali > 0, "Hata ayrintilari: VBA penceresinde Ctrl+G (Immediate).", "Kurulum tamam."), _
           IIf(hatali > 0, vbExclamation, vbInformation), "Eczane kurulum"
End Sub

' Tablolari tersten siler (yeniden kurmak icin). Dikkat: tum veri gider.
Public Sub EczaneTemizle()
    Dim t As Variant, cn As Object
    If MsgBox("Tum eczane tablolari silinecek. Emin misiniz?", vbYesNo + vbExclamation) <> vbYes Then Exit Sub
    Set cn = CurrentProject.Connection
    For Each t In Array("tedarik", "satis", "recete", "muayene", "tedarikci", "eczane_telefon", "eczane", "ilac", "doktor", "hasta")
        On Error Resume Next
        cn.Execute "DROP TABLE " & t, , adExecuteNoRecords
        On Error GoTo 0
    Next t
    Application.RefreshDatabaseWindow
    MsgBox "Tablolar silindi.", vbInformation
End Sub

Private Function DosyaOku(ByVal yol As String) As String
    Dim st As Object
    Set st = CreateObject("ADODB.Stream")
    st.Type = 2                 ' metin
    st.Charset = "utf-8"        ' Turkce karakterler icin
    st.Open
    st.LoadFromFile yol
    DosyaOku = st.ReadText(-1)
    st.Close
End Function

' "--" ile baslayan satirlari atar, metni ";" ile komutlara boler.
Private Function KomutlaraBol(ByVal metin As String) As Collection
    Dim sonuc As New Collection, satirlar As Variant, s As Variant
    Dim temiz As String, parcalar As Variant, p As Variant
    satirlar = Split(Replace(metin, vbCrLf, vbLf), vbLf)
    For Each s In satirlar
        If Left$(Trim$(CStr(s)), 2) <> "--" Then temiz = temiz & CStr(s) & " "
    Next s
    parcalar = Split(temiz, ";")
    For Each p In parcalar
        If Len(Trim$(CStr(p))) > 0 Then sonuc.Add Trim$(CStr(p))
    Next p
    Set KomutlaraBol = sonuc
End Function

' "-- @Ad" satiri yeni sorgunun adini verir; ";" sorguyu bitirir.
Private Function SorgulariKaydet(ByVal yol As String) As Long
    Dim db As DAO.Database, satirlar As Variant, s As Variant
    Dim ad As String, sql As String, satir As String, adet As Long
    If Dir(yol) = "" Then Exit Function
    Set db = CurrentDb
    satirlar = Split(Replace(DosyaOku(yol), vbCrLf, vbLf), vbLf)
    For Each s In satirlar
        satir = Trim$(CStr(s))
        If Left$(satir, 4) = "-- @" Then
            ad = Mid$(satir, 5): sql = ""
        ElseIf Left$(satir, 2) = "--" Or Len(satir) = 0 Then
            ' yorum / bos satir
        ElseIf Len(ad) > 0 Then
            sql = sql & CStr(s) & vbCrLf
            If Right$(satir, 1) = ";" Then
                On Error Resume Next
                db.QueryDefs.Delete ad
                Err.Clear
                db.CreateQueryDef ad, sql
                If Err.Number = 0 Then adet = adet + 1 Else Debug.Print "Sorgu eklenemedi: " & ad & " - " & Err.Description
                On Error GoTo 0
                ad = "": sql = ""
            End If
        End If
    Next s
    SorgulariKaydet = adet
End Function
