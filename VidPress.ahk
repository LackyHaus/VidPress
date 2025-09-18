#Persistent
#NoEnv
#NoTrayIcon
#SingleInstance off
SendMode Input
SetWorkingDir, %A_ScriptDir%
SetBatchLines -1
#Include %A_ScriptDir%\SSSD.ahk
MouseGetPos, MousePozX, MousePozY
GLOBAL ffmpegPath

; Попробуем локальную ffmpeg.exe, иначе - доверимся PATH
ffmpegLocal := A_ScriptDir "\ffmpeg.exe"
if FileExist(ffmpegLocal)
    ffmpegPath := ffmpegLocal
else
    ffmpegPath := "ffmpeg"

; Проверим, доступен ли ffmpeg (без этого будет только трабл)
testInner := Chr(34) . ffmpegPath . Chr(34) . " -version >nul 2>&1"
testCmd := ComSpec . " /c " . Chr(34) . testInner . Chr(34)
RunWait, %testCmd%, , Hide
if ErrorLevel != 0
{
    MsgBox, 16, Ошибка, ffmpeg не найден в PATH и ffmpeg.exe не лежит рядом со скриптом.`nПоложи ffmpeg.exe в папку скрипта или добавь ffmpeg в PATH.
    ExitApp
}

; Создание настроек при первом запуске
if (SSSD_CreateBase("VidPress"))
{
	SSSD_Write("VidPress","Codec_Enable",1)
	SSSD_Write("VidPress","Codec_Value","libx264")
	SSSD_Write("VidPress","CRF_Enable",1)
	SSSD_Write("VidPress","CRF_Value",28)
	SSSD_Write("VidPress","Preset_Enable",1)
	SSSD_Write("VidPress","Preset_Value","veryfast")
	SSSD_Write("VidPress","FPS_Enable",0)
	SSSD_Write("VidPress","FPS_Value",60)
	SSSD_Write("VidPress","Scale_Enable",0)
	SSSD_Write("VidPress","Scale_Value","1920x1080")
	SSSD_Write("VidPress","Extension_Enable",0)
	SSSD_Write("VidPress","Extension_Value","")
	SSSD_Write("VidPress","Param_Enable",0)
	SSSD_Write("VidPress","Param_Value","")
}

; Чтение настроек
Codec_Enable 		:= SSSD_Read("VidPress","Codec_Enable",1)
Codec_Value 		:= SSSD_Read("VidPress","Codec_Value","libx264")
CRF_Enable 			:= SSSD_Read("VidPress","CRF_Enable",1)
CRF_Value 			:= SSSD_Read("VidPress","CRF_Value",28)
Preset_Enable 		:= SSSD_Read("VidPress","Preset_Enable",1)
Preset_Value 		:= SSSD_Read("VidPress","Preset_Value","veryfast")
FPS_Enable 			:= SSSD_Read("VidPress","FPS_Enable",0)
FPS_Value 			:= SSSD_Read("VidPress","FPS_Value",60)
Scale_Enable 		:= SSSD_Read("VidPress","Scale_Enable",0)
Scale_Value 		:= SSSD_Read("VidPress","Scale_Value","1920x1080")
Extension_Enable 	:= SSSD_Read("VidPress","Extension_Enable",0)
Extension_Value 	:= SSSD_Read("VidPress","Extension_Value","")
Param_Enable 		:= SSSD_Read("VidPress","Param_Enable",0)
Param_Value 		:= SSSD_Read("VidPress","Param_Value","")
GoSub, Combine_Keys

; Сжимаем файлы из аргументов запуска
if (IsObject(A_Args) && A_Args.Length() > 0)
{
	Errors := false
    for index, file in A_Args
	{
		if Compress(file, Keys, Extension_Enable ? Extension_Value : "") == false
		Errors := true
	}
	if !Errors
		MsgBox, 0x40, VidPress, Файлы успешно обработаны!, 2
	ExitApp
}







; Интерфейс
Gui Font, s15 Bold, Segoe UI
Gui Add, Text, x0 y0 w520 h27 +0x200 +Center, Настройка сжатия
Gui Font
Gui Font, s15 Italic, Segoe UI
Gui Add, Text, x0 y351 w520 h27 +0x200 +Center, Перетащите файл сюда
Gui Font
Gui Add, Text, x0 y40 w521 h2 +0x10
Gui Add, Text, x0 y312 w525 h2 +0x10
Gui Font, s10 Norm, Segoe UI
Gui Add, CheckBox, 	x55 y72 w217 h23 gGuiUpdate vCodec_Enable, Видеокодек
Gui Add, ComboBox, 	x279 y72 w155 gGuiUpdate vCodec_Value, libx264|libx265
Gui Add, CheckBox, 	x55 y104 w217 h23 gGuiUpdate vCRF_Enable, CRF (качество/размер):
Gui Add, Slider, 	x267 y104 w180 h32 gGuiUpdate vCRF_Value +Tooltip Range0-51, % CRF_Value
Gui Add, CheckBox, 	x55 y136 w216 h23 gGuiUpdate vPreset_Enable, Preset (скорость кодирования):
Gui Add, ComboBox, 	x279 y136 w155 gGuiUpdate vPreset_Value, ultrafast|superfast|veryfast|faster|fast|medium|slow|slower|veryslow
Gui Add, CheckBox, 	x55 y168 w216 h23 gGuiUpdate vFPS_Enable, Фреймрейт (FPS):
Gui Add, Edit, 		x279 y168 w155 h21 gGuiUpdate vFPS_Value +Number +Center, % FPS_Value
Gui Add, CheckBox, 	x55 y200 w216 h23 gGuiUpdate vScale_Enable, Разрешение (ширина x высота):
Gui Add, Edit,		x279 y200 w155 h21 gGuiUpdate vScale_Value +Center, % Scale_Value
Gui Add, CheckBox, 	x55 y232 w216 h23 gGuiUpdate vExtension_Enable, Расширение (mp4 / mkv):
Gui Add, Edit, 		x279 y232 w155 h21 gGuiUpdate vExtension_Value +Center, % Extension_Value
Gui Add, CheckBox, 	x55 y264 w216 h23 gGuiUpdate vParam_Enable, Собственные параметры:
Gui Add, Edit, 		x279 y264 w155 h21 gGuiUpdate vParam_Value +Center, % Param_Value
Gui Font
Gui Font, s12 Bold, Segoe UI
Gui Add, Button, gtt1 x444 y72 w25 h25, ?
Gui Add, Button, gtt2 x444 y104 w25 h25, ?
Gui Add, Button, gtt3 x444 y136 w25 h25, ?
Gui Add, Button, gtt4 x444 y168 w25 h25, ?
Gui Add, Button, gtt5 x444 y200 w25 h25, ?
Gui Add, Button, gtt6 x444 y232 w25 h25, ?
Gui Add, Button, gtt7 x444 y264 w25 h25, ?
Gui Font
Gui Font, s11, Segoe UI
Gui Add, Edit, x22 y320 w469 h25 vKeys +ReadOnly +Center, % Keys
Gui Font
Gui Font

; Вносим значения в настройки
GuiControl,,Codec_Enable,		% Codec_Enable
GuiControl,,CRF_Enable,			% CRF_Enable
GuiControl,,Preset_Enable,		% Preset_Enable
GuiControl,,FPS_Enable,			% FPS_Enable
GuiControl,,Scale_Enable,		% Scale_Enable
GuiControl,,Extension_Enable,	% Extension_Enable
GuiControl,,Param_Enable,		% Param_Enable

GuiControl, ChooseString, Codec_Value, % Codec_Value
GuiControl, ChooseString, Preset_Value, % Preset_Value
GuiControl, ChooseString, Scale_Value, % Scale_Value

Gui Show, w520 h387, VidPress
Return

tt1:
ShowToolTip("Формат сжатия видео. Основное — libx264 (универсальный, совместимый)`nили libx265 (меньше размер, но дольше кодировать).`nДефолт: libx264")
Return
tt2:
ShowToolTip("Постоянный фактор качества: чем меньше число — тем выше качество`nи больше размер. Обычный диапазон 18–28.`nДефолт: 28")
Return
tt3:
ShowToolTip("Баланс скорость/сжатие. Медленный — лучше сжатие, но дольше рендер.`nБыстрый — плохое сжатие, но быстрый рендер.`nДефолт: veryfast")
Return
tt4:
ShowToolTip("Количество кадров в секунду. Можно оставить как в исходнике`nили задать число (например 30).`nДефолт: off")
Return
tt5:
ShowToolTip("Итоговый размер кадра. Пример: 1920x1080.`nМожно оставить исходное.`nДефолт: off")
Return
tt6:
ShowToolTip("Конвертирует в другое расширение.`nНапример: mp4, mkv, avi, mov, flv, mp3 и тд.`nДефолт: off")
Return
tt7:
ShowToolTip("Дополнительные параметры ffmpeg для продвинутых.`nПримеры:`n-b:v 2M — жёсткий видеобитрейт 2 Мбит/с`n-movflags +faststart — быстрое начало воспроизведения в вебе`n-pix_fmt yuv420p — повышает совместимость`nДефолт: off")
Return

; Показываем подсказку по параметру
ShowToolTip(TipText) {
	MouseGetPos, MousePozX, MousePozY

	NewPosX := MousePozX
	NewPosY := MousePozY

	Tooltip, % TipText, MousePozX + 10, MousePozY + 10

	while (MousePozX == NewPosX and MousePozY == NewPosY) {
		MouseGetPos, NewPosX, NewPosY
		sleep, 100
	}
	Tooltip
	Return
}

; Сжатие перетаскиваемых файлов
GuiDropFiles:
files := StrSplit(A_GuiEvent, "`n")
; Перебор всех перетащенных файлов
Errors := false
for index, file in files
{
	if Compress(file, Keys, Extension_Enable ? Extension_Value : "") == false
		Errors := true
}
if !Errors
	MsgBox, 0x40, VidPress, Файлы успешно обработаны!, 2
Return

; Сохранение настроек
GuiEscape:
GuiClose:
Gui, Submit
SSSD_Write("VidPress","Codec_Enable",Codec_Enable)
SSSD_Write("VidPress","Codec_Value",Codec_Value)
SSSD_Write("VidPress","CRF_Enable",CRF_Enable)
SSSD_Write("VidPress","CRF_Value",CRF_Value)
SSSD_Write("VidPress","Preset_Enable",Preset_Enable)
SSSD_Write("VidPress","Preset_Value",Preset_Value)
SSSD_Write("VidPress","FPS_Enable",FPS_Enable)
SSSD_Write("VidPress","FPS_Value",FPS_Value)
SSSD_Write("VidPress","Scale_Enable",Scale_Enable)
SSSD_Write("VidPress","Scale_Value",Scale_Value)
SSSD_Write("VidPress","Extension_Enable",Extension_Enable)
SSSD_Write("VidPress","Extension_Value",Extension_Value)
SSSD_Write("VidPress","Param_Enable",Param_Enable)
SSSD_Write("VidPress","Param_Value",Param_Value)
ExitApp

GuiUpdate:
Gui Submit, NoHide
GoSub, Combine_Keys
GuiControl,,Keys, % Keys
Return

; Генерация параметров
Combine_Keys:
Keys := ""

if Codec_Enable and Codec_Value
	Keys .= " -vcodec " . Codec_Value
if CRF_Enable and CRF_Value != ""
	Keys .= " -crf " . CRF_Value
if Preset_Enable and Preset_Value
	Keys .= " -preset " . Preset_Value
if FPS_Enable and FPS_Value
	Keys .= " -r " . FPS_Value
if Scale_Enable and Scale_Value
	Keys .= " -s " . Scale_Value
if Param_Enable and Param_Value
	Keys .= " " . Param_Value

if !Keys
	Keys .= " -c copy"

Keys .= " "
Return


; Обработка каждого файла по очереди
Compress(input, Keys, Extension) {

	; Удаляем возможные оболочечные кавычки
	input := RegExReplace(input, "^[""]|[""]$","")
	Extension := RegExReplace(Extension, "\.")

	if !FileExist(input)
	{
		MsgBox, 48, Ошибка, Файл не найден:`n%input%
		Return false
	}

	SplitPath, input, fileName, dir, ext, nameNoExt
	
	ext := Extension != "" ? Extension : ext

	output := dir "\" nameNoExt "_VP." ext
	count := 1
	while FileExist(output) ; Проверяем отсутствие файла с таким же названием
	{
		output := dir "\" nameNoExt "_VP(" count ")." ext
		count++
	}

	; Формируем внутреннюю команду ffmpeg
	ffCmdInner := Chr(34) . ffmpegPath . Chr(34)
		. " -y -i " . Chr(34) . input . Chr(34)
		. Keys
		. Chr(34) . output . Chr(34)

	fullCmd := ComSpec . " /c " . Chr(34) . ffCmdInner . Chr(34)
	
	
	ToolTip, Сжимаем.., MousePozX, MousePozY
	SetTimer, ClearTooltip, 1000
	
	; Запускаем и ждём завершения
	RunWait, %fullCmd%, , Hide
	exitCode := ErrorLevel

	if (exitCode != 0)
	{
		WhyError := ErrorHelper(exitCode)
		MsgBox, 48, Ошибка, ffmpeg вернул код %exitCode% %WhyError%`nКоманда ffmpeg:`n%ffCmdInner%
		Return false
	}
	else
	{
		SplitPath, output, fileName
		TrayTip, Обработка видео, Сохранено как:`n%fileName%, 3, 17
		Return true
	}
}


ClearTooltip:
ToolTip
SetTimer, ClearTooltip, Delete
Return

; Подсказки по возможным ошибкам
ErrorHelper(error) {
	ErrorBase := {}
	ErrorBase[-1094995529] := "(неверный аргумент или файл не поддерживается)"
	ErrorBase[-2] := "(неудалось открыть файл)"
	ErrorBase[-12] := "(мало озу)"
	ErrorBase[-22] := "(неверный параметр)"
	ErrorBase[1] := "(возможно, отсутвует аргумент)"
	
	try {
		Return ErrorBase[error]
	}
	catch {
		Return ""
	}
}