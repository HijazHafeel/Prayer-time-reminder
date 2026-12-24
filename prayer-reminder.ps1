Add-Type -AssemblyName System.Windows.Forms, System.Drawing
try {
  Add-Type -TypeDefinition 'using System; using System.Runtime.InteropServices; public class PrayerDpi { [DllImport("user32.dll")] public static extern bool SetProcessDPIAware(); }' -ErrorAction Stop
  [void][PrayerDpi]::SetProcessDPIAware()
} catch { }
$new = $false
$lock = New-Object System.Threading.Mutex($true, 'ColomboPrayerReminder', [ref]$new)
if (-not $new) { [void][System.Windows.Forms.MessageBox]::Show('A reminder is already running. Right-click its tray icon, close it, then open this file again.'); exit }

$url = 'https://raw.githubusercontent.com/jezeelihlas/Thazkirah/main/data/acju-prayer-times.json'
$startFile = Join-Path ([Environment]::GetFolderPath('Startup')) 'Prayer Reminder.lnk'
$dir = Join-Path $env:LOCALAPPDATA 'PrayerReminder'
[void](New-Item -ItemType Directory -Force $dir)
$cfgFile = Join-Path $dir 'settings.json'
$cache = Join-Path $dir 'times.json'

$builtIn = @{}
foreach ($line in (@"
01-01 05:00 06:22 12:15 15:37 16:29 18:07 19:21
01-02 05:00 06:23 12:16 15:37 16:29 18:08 19:22
01-03 05:01 06:23 12:16 15:38 16:30 18:08 19:22
01-04 05:01 06:24 12:17 15:38 16:30 18:09 19:23
01-05 05:01 06:24 12:17 15:39 16:31 18:09 19:23
01-06 05:02 06:24 12:18 15:39 16:31 18:10 19:24
01-07 05:02 06:25 12:18 15:39 16:32 18:10 19:24
01-08 05:03 06:25 12:18 15:40 16:32 18:11 19:24
01-09 05:03 06:25 12:19 15:40 16:33 18:11 19:25
01-10 05:04 06:26 12:19 15:41 16:33 18:12 19:25
01-11 05:04 06:26 12:20 15:41 16:34 18:12 19:26
01-12 05:04 06:26 12:20 15:42 16:34 18:13 19:26
01-13 05:05 06:27 12:20 15:42 16:35 18:13 19:27
01-14 05:05 06:27 12:21 15:42 16:35 18:14 19:27
01-15 05:06 06:27 12:21 15:43 16:36 18:14 19:27
01-16 05:06 06:27 12:22 15:43 16:36 18:15 19:28
01-17 05:06 06:28 12:22 15:43 16:37 18:15 19:28
01-18 05:07 06:28 12:22 15:44 16:37 18:15 19:28
01-19 05:07 06:28 12:23 15:44 16:37 18:16 19:29
01-20 05:07 06:29 12:23 15:45 16:38 18:16 19:29
01-21 05:07 06:29 12:23 15:45 16:38 18:17 19:29
01-22 05:08 06:29 12:23 15:45 16:39 18:17 19:30
01-23 05:08 06:29 12:24 15:46 16:39 18:17 19:30
01-24 05:08 06:29 12:24 15:46 16:39 18:18 19:30
01-25 05:09 06:29 12:24 15:46 16:40 18:18 19:30
01-26 05:09 06:29 12:24 15:46 16:40 18:18 19:31
01-27 05:09 06:29 12:25 15:46 16:40 18:19 19:31
01-28 05:09 06:30 12:25 15:47 16:41 18:19 19:31
01-29 05:09 06:30 12:25 15:47 16:41 18:19 19:31
01-30 05:10 06:30 12:25 15:47 16:41 18:20 19:31
01-31 05:10 06:30 12:25 15:47 16:42 18:20 19:32
02-01 05:10 06:30 12:26 15:47 16:42 18:20 19:32
02-02 05:10 06:30 12:26 15:47 16:42 18:21 19:32
02-03 05:10 06:30 12:26 15:48 16:42 18:21 19:32
02-04 05:10 06:30 12:26 15:48 16:43 18:21 19:32
02-05 05:10 06:30 12:26 15:48 16:43 18:21 19:33
02-06 05:10 06:29 12:26 15:48 16:43 18:22 19:33
02-07 05:10 06:29 12:26 15:48 16:43 18:22 19:33
02-08 05:10 06:29 12:26 15:48 16:43 18:22 19:33
02-09 05:10 06:29 12:26 15:48 16:43 18:22 19:33
02-10 05:10 06:29 12:26 15:48 16:44 18:22 19:33
02-11 05:10 06:29 12:26 15:47 16:44 18:23 19:33
02-12 05:10 06:29 12:26 15:47 16:44 18:23 19:33
02-13 05:10 06:29 12:26 15:47 16:44 18:23 19:33
02-14 05:10 06:28 12:26 15:47 16:44 18:23 19:33
02-15 05:10 06:28 12:26 15:47 16:44 18:23 19:33
02-16 05:10 06:28 12:26 15:47 16:44 18:23 19:33
02-17 05:10 06:28 12:26 15:47 16:44 18:23 19:33
02-18 05:10 06:28 12:26 15:47 16:44 18:24 19:33
02-19 05:09 06:27 12:26 15:46 16:44 18:24 19:33
02-20 05:09 06:27 12:26 15:46 16:44 18:24 19:33
02-21 05:09 06:27 12:26 15:46 16:44 18:24 19:33
02-22 05:09 06:27 12:26 15:46 16:44 18:24 19:33
02-23 05:09 06:26 12:26 15:45 16:44 18:24 19:33
02-24 05:08 06:26 12:25 15:45 16:44 18:24 19:33
02-25 05:08 06:25 12:25 15:45 16:44 18:24 19:33
02-26 05:08 06:25 12:25 15:44 16:44 18:24 19:33
02-27 05:08 06:25 12:25 15:44 16:44 18:24 19:33
02-28 05:07 06:25 12:25 15:44 16:43 18:24 19:33
02-29 05:07 06:24 12:25 15:43 16:43 18:24 19:33
03-01 05:07 06:24 12:24 15:43 16:43 18:24 19:33
03-02 05:06 06:23 12:24 15:42 16:43 18:24 19:33
03-03 05:06 06:23 12:24 15:42 16:43 18:24 19:33
03-04 05:06 06:23 12:24 15:41 16:43 18:24 19:33
03-05 05:05 06:22 12:23 15:41 16:42 18:24 19:33
03-06 05:05 06:22 12:23 15:40 16:42 18:24 19:33
03-07 05:05 06:21 12:23 15:40 16:42 18:24 19:32
03-08 05:04 06:21 12:23 15:39 16:42 18:24 19:32
03-09 05:04 06:20 12:23 15:39 16:41 18:24 19:32
03-10 05:03 06:20 12:22 15:38 16:41 18:24 19:32
03-11 05:03 06:20 12:22 15:37 16:41 18:23 19:32
03-12 05:02 06:19 12:22 15:37 16:40 18:23 19:32
03-13 05:02 06:19 12:21 15:36 16:40 18:23 19:32
03-14 05:02 06:18 12:21 15:36 16:40 18:23 19:32
03-15 05:01 06:18 12:21 15:35 16:39 18:23 19:32
03-16 05:01 06:17 12:21 15:34 16:39 18:23 19:32
03-17 05:00 06:17 12:20 15:34 16:39 18:23 19:31
03-18 05:00 06:16 12:20 15:33 16:38 18:23 19:31
03-19 04:59 06:16 12:20 15:32 16:38 18:23 19:31
03-20 04:59 06:15 12:19 15:31 16:38 18:23 19:31
03-21 04:58 06:15 12:19 15:31 16:37 18:23 19:31
03-22 04:58 06:14 12:19 15:30 16:37 18:22 19:31
03-23 04:57 06:14 12:19 15:29 16:37 18:22 19:31
03-24 04:57 06:13 12:18 15:28 16:37 18:22 19:31
03-25 04:56 06:13 12:18 15:28 16:36 18:22 19:31
03-26 04:56 06:12 12:18 15:27 16:36 18:22 19:31
03-27 04:55 06:12 12:17 15:26 16:36 18:22 19:31
03-28 04:55 06:11 12:17 15:25 16:36 18:22 19:30
03-29 04:54 06:11 12:17 15:24 16:35 18:22 19:30
03-30 04:53 06:10 12:16 15:23 16:35 18:22 19:30
03-31 04:53 06:10 12:16 15:22 16:35 18:21 19:30
04-01 04:52 06:09 12:16 15:21 16:33 18:21 19:30
04-02 04:52 06:09 12:16 15:20 16:32 18:21 19:30
04-03 04:51 06:08 12:15 15:20 16:32 18:21 19:30
04-04 04:51 06:08 12:15 15:19 16:31 18:21 19:30
04-05 04:50 06:07 12:15 15:18 16:31 18:21 19:30
04-06 04:50 06:07 12:14 15:17 16:30 18:21 19:30
04-07 04:49 06:06 12:14 15:16 16:30 18:21 19:30
04-08 04:48 06:06 12:14 15:15 16:30 18:21 19:30
04-09 04:48 06:05 12:14 15:16 16:30 18:21 19:30
04-10 04:47 06:05 12:13 15:16 16:30 18:21 19:30
04-11 04:47 06:05 12:13 15:17 16:30 18:20 19:30
04-12 04:46 06:04 12:13 15:18 16:30 18:20 19:30
04-13 04:46 06:04 12:12 15:18 16:30 18:20 19:30
04-14 04:45 06:03 12:12 15:19 16:30 18:20 19:30
04-15 04:45 06:03 12:12 15:19 16:31 18:20 19:30
04-16 04:44 06:02 12:12 15:19 16:31 18:20 19:30
04-17 04:44 06:02 12:12 15:20 16:31 18:20 19:30
04-18 04:43 06:02 12:11 15:20 16:31 18:20 19:30
04-19 04:43 06:01 12:11 15:21 16:31 18:20 19:30
04-20 04:42 06:01 12:11 15:21 16:31 18:20 19:30
04-21 04:42 06:00 12:11 15:22 16:31 18:20 19:30
04-22 04:41 06:00 12:10 15:22 16:31 18:20 19:30
04-23 04:41 06:00 12:10 15:22 16:32 18:20 19:31
04-24 04:40 05:59 12:10 15:23 16:32 18:20 19:31
04-25 04:40 05:59 12:10 15:23 16:32 18:20 19:31
04-26 04:39 05:59 12:10 15:24 16:32 18:20 19:31
04-27 04:39 05:58 12:10 15:24 16:32 18:20 19:31
04-28 04:38 05:58 12:09 15:24 16:32 18:20 19:31
04-29 04:38 05:58 12:09 15:25 16:32 18:20 19:31
04-30 04:37 05:57 12:09 15:25 16:32 18:20 19:31
05-01 04:37 05:57 12:09 15:25 16:32 18:20 19:31
05-02 04:37 05:57 12:09 15:26 16:33 18:20 19:32
05-03 04:36 05:56 12:09 15:26 16:33 18:20 19:32
05-04 04:36 05:56 12:09 15:26 16:33 18:20 19:32
05-05 04:35 05:56 12:09 15:27 16:33 18:20 19:32
05-06 04:35 05:56 12:09 15:27 16:33 18:20 19:32
05-07 04:35 05:55 12:08 15:27 16:33 18:20 19:33
05-08 04:34 05:55 12:08 15:28 16:33 18:21 19:33
05-09 04:34 05:55 12:08 15:28 16:34 18:21 19:33
05-10 04:34 05:55 12:08 15:28 16:34 18:21 19:33
05-11 04:33 05:55 12:08 15:29 16:34 18:21 19:34
05-12 04:33 05:55 12:08 15:29 16:34 18:21 19:34
05-13 04:33 05:54 12:08 15:29 16:34 18:21 19:34
05-14 04:33 05:54 12:08 15:30 16:35 18:21 19:34
05-15 04:32 05:54 12:08 15:30 16:35 18:21 19:35
05-16 04:32 05:54 12:08 15:31 16:35 18:22 19:35
05-17 04:32 05:54 12:08 15:31 16:35 18:22 19:35
05-18 04:32 05:54 12:08 15:31 16:35 18:22 19:35
05-19 04:31 05:54 12:08 15:31 16:35 18:22 19:36
05-20 04:31 05:54 12:08 15:32 16:36 18:22 19:36
05-21 04:31 05:54 12:09 15:32 16:36 18:22 19:36
05-22 04:31 05:54 12:09 15:32 16:36 18:23 19:36
05-23 04:31 05:54 12:09 15:33 16:36 18:23 19:37
05-24 04:31 05:53 12:09 15:33 16:36 18:23 19:37
05-25 04:30 05:53 12:09 15:33 16:37 18:23 19:38
05-26 04:30 05:53 12:09 15:34 16:37 18:23 19:38
05-27 04:30 05:53 12:09 15:34 16:37 18:24 19:38
05-28 04:30 05:54 12:09 15:34 16:37 18:24 19:39
05-29 04:30 05:54 12:09 15:35 16:37 18:24 19:39
05-30 04:30 05:54 12:09 15:35 16:38 18:24 19:39
05-31 04:30 05:54 12:10 15:35 16:38 18:25 19:39
06-01 04:30 05:54 12:10 15:35 16:38 18:25 19:40
06-02 04:30 05:54 12:10 15:36 16:38 18:25 19:40
06-03 04:30 05:54 12:10 15:36 16:39 18:25 19:40
06-04 04:30 05:54 12:10 15:37 16:39 18:26 19:41
06-05 04:30 05:54 12:10 15:37 16:39 18:26 19:41
06-06 04:30 05:54 12:11 15:37 16:39 18:26 19:41
06-07 04:30 05:54 12:11 15:37 16:40 18:26 19:42
06-08 04:30 05:54 12:11 15:38 16:40 18:27 19:42
06-09 04:30 05:55 12:11 15:38 16:40 18:27 19:42
06-10 04:30 05:55 12:11 15:38 16:40 18:27 19:43
06-11 04:30 05:55 12:12 15:38 16:41 18:27 19:43
06-12 04:30 05:55 12:12 15:39 16:41 18:28 19:43
06-13 04:30 05:55 12:12 15:39 16:41 18:28 19:43
06-14 04:31 05:55 12:12 15:39 16:41 18:28 19:44
06-15 04:31 05:56 12:12 15:40 16:42 18:28 19:44
06-16 04:31 05:56 12:13 15:40 16:42 18:28 19:44
06-17 04:31 05:56 12:13 15:40 16:42 18:29 19:45
06-18 04:31 05:56 12:13 15:40 16:42 18:29 19:45
06-19 04:31 05:56 12:13 15:41 16:42 18:29 19:45
06-20 04:32 05:57 12:13 15:41 16:43 18:29 19:45
06-21 04:32 05:57 12:14 15:41 16:43 18:30 19:46
06-22 04:32 05:57 12:14 15:41 16:43 18:30 19:46
06-23 04:32 05:57 12:14 15:41 16:43 18:30 19:46
06-24 04:33 05:57 12:14 15:42 16:44 18:30 19:46
06-25 04:33 05:58 12:15 15:42 16:44 18:31 19:46
06-26 04:33 05:58 12:15 15:42 16:44 18:31 19:47
06-27 04:33 05:58 12:15 15:42 16:44 18:31 19:47
06-28 04:34 05:58 12:15 15:42 16:44 18:31 19:47
06-29 04:34 05:59 12:15 15:43 16:44 18:31 19:47
06-30 04:34 05:59 12:16 15:43 16:45 18:31 19:47
07-01 04:34 05:59 12:16 15:43 16:45 18:32 19:47
07-02 04:35 05:59 12:16 15:43 16:45 18:32 19:47
07-03 04:35 05:59 12:16 15:43 16:45 18:32 19:47
07-04 04:35 06:00 12:16 15:43 16:45 18:32 19:48
07-05 04:35 06:00 12:16 15:43 16:45 18:32 19:48
07-06 04:36 06:00 12:17 15:43 16:46 18:32 19:48
07-07 04:36 06:00 12:17 15:43 16:46 18:32 19:48
07-08 04:36 06:01 12:17 15:43 16:46 18:32 19:48
07-09 04:37 06:01 12:17 15:43 16:46 18:32 19:48
07-10 04:37 06:01 12:17 15:44 16:46 18:33 19:48
07-11 04:37 06:01 12:17 15:43 16:46 18:33 19:48
07-12 04:37 06:01 12:18 15:43 16:46 18:33 19:48
07-13 04:38 06:02 12:18 15:43 16:46 18:33 19:48
07-14 04:38 06:02 12:18 15:43 16:46 18:33 19:48
07-15 04:38 06:02 12:18 15:43 16:46 18:33 19:47
07-16 04:39 06:02 12:18 15:43 16:46 18:33 19:47
07-17 04:39 06:02 12:18 15:43 16:46 18:33 19:47
07-18 04:39 06:02 12:18 15:43 16:46 18:33 19:47
07-19 04:40 06:03 12:18 15:43 16:46 18:33 19:47
07-20 04:40 06:03 12:18 15:43 16:46 18:33 19:47
07-21 04:40 06:03 12:18 15:42 16:46 18:32 19:47
07-22 04:40 06:03 12:18 15:42 16:46 18:32 19:46
07-23 04:41 06:03 12:18 15:42 16:46 18:32 19:46
07-24 04:41 06:04 12:18 15:42 16:46 18:32 19:46
07-25 04:41 06:04 12:18 15:41 16:45 18:32 19:46
07-26 04:41 06:04 12:18 15:41 16:45 18:32 19:46
07-27 04:42 06:04 12:18 15:41 16:45 18:32 19:45
07-28 04:42 06:04 12:18 15:41 16:45 18:32 19:45
07-29 04:42 06:04 12:18 15:40 16:45 18:32 19:45
07-30 04:42 06:04 12:18 15:40 16:45 18:31 19:44
07-31 04:43 06:04 12:18 15:40 16:44 18:31 19:44
08-01 04:43 06:04 12:18 15:39 16:44 18:31 19:44
08-02 04:43 06:04 12:18 15:39 16:44 18:31 19:44
08-03 04:43 06:05 12:18 15:38 16:44 18:31 19:43
08-04 04:43 06:05 12:18 15:38 16:43 18:30 19:43
08-05 04:44 06:05 12:18 15:37 16:43 18:30 19:43
08-06 04:44 06:05 12:18 15:37 16:43 18:30 19:42
08-07 04:44 06:05 12:18 15:37 16:42 18:30 19:42
08-08 04:44 06:05 12:18 15:36 16:42 18:29 19:41
08-09 04:44 06:05 12:17 15:36 16:42 18:29 19:41
08-10 04:44 06:05 12:17 15:35 16:41 18:29 19:41
08-11 04:45 06:05 12:17 15:34 16:41 18:28 19:40
08-12 04:45 06:05 12:17 15:34 16:41 18:28 19:40
08-13 04:45 06:05 12:17 15:33 16:40 18:28 19:39
08-14 04:45 06:05 12:17 15:32 16:40 18:27 19:39
08-15 04:45 06:05 12:16 15:32 16:39 18:27 19:38
08-16 04:45 06:05 12:16 15:31 16:39 18:27 19:38
08-17 04:45 06:05 12:16 15:30 16:38 18:26 19:37
08-18 04:45 06:05 12:16 15:30 16:38 18:26 19:37
08-19 04:45 06:05 12:16 15:29 16:37 18:26 19:36
08-20 04:45 06:05 12:15 15:28 16:37 18:25 19:36
08-21 04:45 06:04 12:15 15:27 16:36 18:25 19:35
08-22 04:46 06:04 12:15 15:26 16:36 18:24 19:35
08-23 04:46 06:04 12:15 15:25 16:35 18:24 19:34
08-24 04:46 06:04 12:14 15:25 16:35 18:23 19:34
08-25 04:46 06:04 12:14 15:24 16:34 18:23 19:33
08-26 04:45 06:04 12:14 15:23 16:33 18:22 19:32
08-27 04:46 06:04 12:13 15:22 16:33 18:22 19:32
08-28 04:46 06:04 12:13 15:21 16:32 18:22 19:31
08-29 04:46 06:04 12:13 15:20 16:31 18:21 19:31
08-30 04:46 06:04 12:13 15:19 16:31 18:21 19:30
08-31 04:45 06:03 12:12 15:18 16:30 18:20 19:30
09-01 04:45 06:03 12:12 15:17 16:29 18:20 19:29
09-02 04:45 06:03 12:12 15:16 16:29 18:19 19:28
09-03 04:45 06:03 12:11 15:15 16:28 18:18 19:28
09-04 04:45 06:03 12:11 15:13 16:27 18:18 19:27
09-05 04:45 06:03 12:11 15:12 16:27 18:18 19:27
09-06 04:45 06:02 12:10 15:12 16:26 18:17 19:26
09-07 04:45 06:02 12:10 15:12 16:26 18:16 19:26
09-08 04:45 06:02 12:10 15:13 16:26 18:16 19:25
09-09 04:45 06:02 12:09 15:13 16:26 18:15 19:24
09-10 04:45 06:02 12:09 15:13 16:25 18:15 19:24
09-11 04:45 06:02 12:09 15:13 16:25 18:14 19:23
09-12 04:45 06:02 12:08 15:14 16:25 18:14 19:23
09-13 04:45 06:01 12:08 15:14 16:25 18:13 19:22
09-14 04:44 06:01 12:07 15:14 16:25 18:13 19:21
09-15 04:44 06:01 12:07 15:14 16:24 18:12 19:21
09-16 04:44 06:01 12:07 15:14 16:24 18:12 19:20
09-17 04:44 06:01 12:06 15:15 16:24 18:11 19:20
09-18 04:44 06:01 12:06 15:15 16:24 18:10 19:19
09-19 04:44 06:00 12:06 15:15 16:24 18:10 19:18
09-20 04:44 06:00 12:05 15:15 16:23 18:09 19:18
09-21 04:43 06:00 12:05 15:15 16:23 18:09 19:17
09-22 04:43 06:00 12:04 15:15 16:23 18:08 19:17
09-23 04:43 06:00 12:04 15:16 16:22 18:07 19:16
09-24 04:43 06:00 12:04 15:16 16:22 18:07 19:16
09-25 04:43 06:00 12:04 15:16 16:22 18:07 19:15
09-26 04:43 05:59 12:03 15:16 16:22 18:06 19:15
09-27 04:43 05:59 12:03 15:16 16:21 18:05 19:14
09-28 04:43 05:59 12:03 15:16 16:21 18:05 19:13
09-29 04:42 05:59 12:02 15:16 16:21 18:04 19:13
09-30 04:42 05:59 12:02 15:16 16:21 18:04 19:12
10-01 04:42 05:59 12:02 15:16 16:20 18:03 19:12
10-02 04:42 05:59 12:01 15:16 16:20 18:03 19:12
10-03 04:42 05:58 12:01 15:16 16:20 18:02 19:11
10-04 04:42 05:58 12:01 15:17 16:19 18:02 19:11
10-05 04:41 05:58 12:00 15:16 16:19 18:01 19:10
10-06 04:41 05:58 12:00 15:17 16:19 18:01 19:10
10-07 04:41 05:58 12:00 15:16 16:19 18:01 19:09
10-08 04:41 05:58 11:59 15:17 16:18 18:00 19:09
10-09 04:41 05:58 11:59 15:17 16:18 18:00 19:08
10-10 04:41 05:58 11:59 15:17 16:18 17:59 19:08
10-11 04:41 05:58 11:59 15:17 16:17 17:59 19:08
10-12 04:41 05:58 11:58 15:17 16:17 17:58 19:07
10-13 04:40 05:57 11:58 15:16 16:17 17:58 19:07
10-14 04:40 05:57 11:58 15:17 16:17 17:58 19:06
10-15 04:40 05:57 11:58 15:17 16:16 17:57 19:06
10-16 04:40 05:57 11:58 15:17 16:16 17:57 19:06
10-17 04:40 05:57 11:57 15:17 16:16 17:56 19:05
10-18 04:40 05:57 11:57 15:17 16:16 17:56 19:05
10-19 04:40 05:57 11:57 15:17 16:15 17:56 19:05
10-20 04:40 05:57 11:57 15:17 16:15 17:55 19:05
10-21 04:40 05:57 11:57 15:16 16:15 17:55 19:04
10-22 04:40 05:57 11:56 15:17 16:15 17:54 19:04
10-23 04:40 05:57 11:56 15:17 16:14 17:54 19:04
10-24 04:40 05:57 11:56 15:17 16:14 17:54 19:04
10-25 04:39 05:57 11:56 15:17 16:14 17:54 19:03
10-26 04:39 05:57 11:56 15:17 16:14 17:53 19:03
10-27 04:39 05:58 11:56 15:17 16:14 17:53 19:03
10-28 04:39 05:58 11:56 15:17 16:14 17:53 19:03
10-29 04:40 05:58 11:56 15:17 16:13 17:53 19:03
10-30 04:39 05:58 11:56 15:17 16:13 17:52 19:03
10-31 04:40 05:58 11:56 15:17 16:13 17:52 19:02
11-01 04:40 05:58 11:56 15:17 16:13 17:52 19:03
11-02 04:39 05:58 11:56 15:17 16:13 17:52 19:02
11-03 04:39 05:58 11:56 15:17 16:13 17:52 19:02
11-04 04:40 05:59 11:56 15:17 16:13 17:51 19:02
11-05 04:40 05:59 11:56 15:17 16:13 17:51 19:02
11-06 04:40 05:59 11:56 15:17 16:13 17:51 19:02
11-07 04:40 05:59 11:56 15:17 16:12 17:51 19:02
11-08 04:40 05:59 11:56 15:17 16:12 17:51 19:02
11-09 04:40 06:00 11:56 15:18 16:13 17:51 19:02
11-10 04:40 06:00 11:56 15:18 16:12 17:51 19:02
11-11 04:40 06:00 11:56 15:18 16:12 17:51 19:02
11-12 04:40 06:00 11:56 15:18 16:12 17:51 19:03
11-13 04:41 06:01 11:56 15:18 16:13 17:51 19:03
11-14 04:41 06:01 11:56 15:18 16:13 17:51 19:03
11-15 04:41 06:01 11:57 15:18 16:13 17:51 19:03
11-16 04:41 06:02 11:57 15:19 16:13 17:51 19:03
11-17 04:41 06:02 11:57 15:19 16:13 17:51 19:03
11-18 04:42 06:02 11:57 15:19 16:13 17:51 19:03
11-19 04:42 06:03 11:57 15:19 16:13 17:51 19:04
11-20 04:42 06:03 11:58 15:19 16:13 17:51 19:04
11-21 04:42 06:03 11:58 15:20 16:13 17:52 19:04
11-22 04:43 06:04 11:58 15:20 16:13 17:52 19:04
11-23 04:43 06:04 11:58 15:20 16:14 17:52 19:05
11-24 04:43 06:05 11:59 15:20 16:14 17:52 19:05
11-25 04:44 06:05 11:59 15:21 16:14 17:52 19:05
11-26 04:44 06:05 11:59 15:21 16:14 17:52 19:05
11-27 04:44 06:06 12:00 15:21 16:14 17:53 19:06
11-28 04:44 06:06 12:00 15:22 16:15 17:53 19:06
11-29 04:45 06:06 12:00 15:22 16:15 17:53 19:07
11-30 04:45 06:07 12:01 15:22 16:15 17:53 19:07
12-01 04:45 06:07 12:01 15:23 16:15 17:54 19:07
12-02 04:46 06:08 12:01 15:23 16:16 17:54 19:07
12-03 04:46 06:08 12:02 15:23 16:16 17:54 19:08
12-04 04:47 06:09 12:02 15:24 16:16 17:55 19:08
12-05 04:47 06:09 12:03 15:24 16:17 17:55 19:09
12-06 04:47 06:10 12:03 15:25 16:17 17:56 19:09
12-07 04:48 06:10 12:04 15:25 16:17 17:56 19:10
12-08 04:48 06:11 12:04 15:25 16:18 17:56 19:10
12-09 04:49 06:11 12:04 15:26 16:18 17:57 19:11
12-10 04:49 06:12 12:05 15:26 16:19 17:57 19:11
12-11 04:50 06:12 12:05 15:27 16:19 17:57 19:11
12-12 04:50 06:13 12:06 15:27 16:19 17:58 19:12
12-13 04:51 06:13 12:06 15:28 16:20 17:58 19:12
12-14 04:51 06:14 12:07 15:28 16:20 17:59 19:13
12-15 04:51 06:14 12:07 15:29 16:21 17:59 19:13
12-16 04:52 06:15 12:08 15:29 16:21 17:59 19:14
12-17 04:52 06:15 12:08 15:30 16:22 18:00 19:14
12-18 04:53 06:16 12:09 15:30 16:22 18:01 19:15
12-19 04:53 06:16 12:09 15:31 16:23 18:01 19:15
12-20 04:54 06:17 12:10 15:31 16:23 18:01 19:16
12-21 04:54 06:17 12:10 15:32 16:23 18:02 19:16
12-22 04:55 06:18 12:11 15:32 16:24 18:02 19:17
12-23 04:55 06:18 12:11 15:32 16:25 18:03 19:17
12-24 04:56 06:19 12:12 15:33 16:25 18:03 19:18
12-25 04:56 06:19 12:12 15:34 16:26 18:04 19:18
12-26 04:57 06:20 12:13 15:34 16:26 18:05 19:19
12-27 04:57 06:20 12:13 15:35 16:27 18:05 19:19
12-28 04:58 06:21 12:14 15:35 16:27 18:05 19:20
12-29 04:58 06:21 12:14 15:35 16:28 18:06 19:20
12-30 04:59 06:22 12:15 15:36 16:28 18:07 19:21
12-31 04:59 06:22 12:15 15:36 16:29 18:07 19:21
"@ -split "`n")) { $p = $line.Trim() -split ' '; $builtIn[$p[0]] = $p[1..7] }
$script:table = $builtIn

$script:cfg = @{ hanafi = $false; lead = 10; sound = $true; startup = $true; checked = '' }
if (Test-Path -LiteralPath $cfgFile) {
  try {
    $saved = Get-Content -Raw -LiteralPath $cfgFile -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
    if ($saved.hanafi -is [bool]) { $script:cfg.hanafi = $saved.hanafi }
    if ($saved.sound -is [bool]) { $script:cfg.sound = $saved.sound }
    if ($saved.startup -is [bool]) { $script:cfg.startup = $saved.startup }
    if ([string]$saved.lead -in @('0', '5', '10', '15')) { $script:cfg.lead = [int]$saved.lead }
    $checkedDate = [DateTime]::MinValue
    if ([DateTime]::TryParseExact([string]$saved.checked, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::None, [ref]$checkedDate) -and $checkedDate.Date -le (Get-Date).Date -and $checkedDate.Date -ge (Get-Date).Date.AddYears(-2)) {
      $script:cfg.checked = $checkedDate.ToString('yyyy-MM-dd')
    }
  } catch { }
}
function Save-Cfg {
  $tempCfg = "$cfgFile.tmp"
  $script:cfg | ConvertTo-Json | Set-Content -LiteralPath $tempCfg -Encoding UTF8
  Move-Item -LiteralPath $tempCfg -Destination $cfgFile -Force
}
function Remove-LegacyStartup {
  $legacyFile = Join-Path ([Environment]::GetFolderPath('Startup')) 'prayer-reminder.bat'
  if (-not (Test-Path -LiteralPath $legacyFile)) { return }
  try {
    $legacyText = Get-Content -Raw -LiteralPath $legacyFile -ErrorAction Stop
    if ($legacyText.Contains("Mutex(`$true, 'ColomboPrayerReminder'") -and $legacyText.Contains('raw.githubusercontent.com/jezeelihlas/Thazkirah')) {
      Remove-Item -LiteralPath $legacyFile -Force
    }
  } catch { }
}
function Set-Startup {
  if ($script:cfg.startup) {
    Remove-LegacyStartup
    $shell = New-Object -ComObject WScript.Shell
    $shortcut = $shell.CreateShortcut($startFile)
    $shortcut.TargetPath = Join-Path $PSHOME 'powershell.exe'
    $shortcut.Arguments = '-NoLogo -NoProfile -NonInteractive -WindowStyle Hidden -File "' + $PSCommandPath + '"'
    $shortcut.WorkingDirectory = Split-Path -Parent $PSCommandPath
    $shortcut.WindowStyle = 7
    $shortcut.Description = 'Colombo prayer time reminders'
    $shortcut.Save()
  }
  else {
    if (Test-Path -LiteralPath $startFile) { Remove-Item -LiteralPath $startFile }
    Remove-LegacyStartup
  }
}

# Accept downloaded data only if complete and within 5 minutes of the built-in table
function Read-Times($json) {
  $zone = ($json | ConvertFrom-Json).zones.'01'
  $out = @{}
  foreach ($key in $builtIn.Keys) {
    $m, $d = $key -split '-'
    $row = @($zone.$m.days.$d)
    if ($row.Count -ne 7) { throw 'incomplete' }
    for ($i = 0; $i -lt 7; $i++) {
      if ($row[$i] -notmatch '^\d\d:\d\d$') { throw 'bad time' }
      if ([math]::Abs(([TimeSpan]$row[$i] - [TimeSpan]$builtIn[$key][$i]).TotalMinutes) -gt 5) { throw 'suspicious change' }
    }
    $out[$key] = $row
  }
  $out
}
function Update-Times {
  $response = $null
  $stream = $null
  $memory = $null
  try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $request = [System.Net.HttpWebRequest]::Create($url)
    $request.Method = 'GET'
    $request.Timeout = 15000
    $request.ReadWriteTimeout = 15000
    $request.AllowAutoRedirect = $false
    $request.UseDefaultCredentials = $false
    $response = $request.GetResponse()
    if ($response.StatusCode -ne [Net.HttpStatusCode]::OK -or $response.ResponseUri.Host -ne 'raw.githubusercontent.com') { throw 'unexpected response' }
    if ($response.ContentLength -gt 1048576) { throw 'response too large' }
    $stream = $response.GetResponseStream()
    $memory = New-Object System.IO.MemoryStream
    $buffer = New-Object byte[] 8192
    while (($read = $stream.Read($buffer, 0, $buffer.Length)) -gt 0) {
      if ($memory.Length + $read -gt 1048576) { throw 'response too large' }
      $memory.Write($buffer, 0, $read)
    }
    $text = [Text.Encoding]::UTF8.GetString($memory.ToArray())
    $newTable = Read-Times $text
    $tempCache = "$cache.tmp"
    Set-Content -LiteralPath $tempCache -Value $text -Encoding UTF8
    Move-Item -LiteralPath $tempCache -Destination $cache -Force
    $script:table = $newTable
    $script:cfg.checked = (Get-Date).ToString('yyyy-MM-dd'); Save-Cfg
    return $true
  } catch { return $false }
  finally {
    if ($memory) { $memory.Dispose() }
    if ($stream) { $stream.Dispose() }
    if ($response) { $response.Dispose() }
  }
}
if (Test-Path $cache) { try { $script:table = Read-Times (Get-Content -Raw $cache) } catch {} }

function Get-Today($now) {
  $row = $script:table[$now.ToString('MM-dd')]
  $asr = 3; if ($script:cfg.hanafi) { $asr = 4 }
  foreach ($x in @(@('Fajr',0), @('Luhr',2), @('Asr',$asr), @('Maghrib',5), @('Isha',6))) {
    [pscustomobject]@{ Name = $x[0]; At = $now.Date + [TimeSpan]$row[$x[1]] }
  }
}
function Now-LK { [DateTime]::UtcNow.AddMinutes(330) }
function Get-NextPrayer($now) {
  return @(Get-Today $now) |
    Where-Object { $_.At.Date -eq $now.Date -and $_.At -gt $now } |
    Select-Object -First 1
}
function Update-NextLabel {
  if (-not $script:form -or $script:form.IsDisposed -or -not $script:countLabel) { return }
  $now = Now-LK
  $isToday = ($script:viewDate.Date -eq $now.Date)
  $isFuture = ($script:viewDate.Date -gt $now.Date)
  $script:dateNavLabel.Text = $script:viewDate.ToString('ddd, d MMM yyyy')
  $script:todayButton.Enabled = -not $isToday
  if ($script:sectionTitle) {
    $script:sectionTitle.Text = if ($isToday) { 'TODAY''S PRAYERS' } else { 'PRAYERS ON THIS DATE' }
  }
  $next = $null
  if ($isToday) {
    $next = Get-NextPrayer $now
    $script:heroKicker.Text = 'NEXT PRAYER'
    if ($script:selectedPrayer -ge 0 -and $script:selectedPrayer -lt $script:displayItems.Count) {
      $next = $script:displayItems[$script:selectedPrayer]
      $script:heroKicker.Text = 'COUNTDOWN TO SELECTED PRAYER'
    }
  } else {
    $row = $script:table[$script:viewDate.ToString('MM-dd')]
    $script:heroKicker.Text = if ($isFuture) { 'SCHEDULE PREVIEW' } else { 'PAST SCHEDULE' }
    if ($row) {
      $next = [pscustomobject]@{ Name = 'Fajr'; At = $script:viewDate.Date + [TimeSpan]$row[0] }
    } else {
      $script:nameLabel.Text = 'No timetable'
      $script:countLabel.Text = 'Unavailable'
      $script:atLabel.Text = 'No ACJU data for this date'
    }
  }

  if ($next) {
    $script:nameLabel.Text = $next.Name
    if ($isToday -and $next.At -gt $now) {
      $remaining = $next.At - $now
      $script:countLabel.Text = '{0:00}:{1:00}:{2:00}' -f [int]$remaining.TotalHours, $remaining.Minutes, $remaining.Seconds
      $script:atLabel.Text = 'at ' + $next.At.ToString('h:mm tt')
    } elseif ($isToday) {
      $script:countLabel.Text = if ($next.At -eq $now) { '00:00:00' } else { 'Passed' }
      $script:atLabel.Text = if ($next.At -eq $now) { 'Prayer time now' } else { 'at ' + $next.At.ToString('h:mm tt') + ' · earlier today' }
    } else {
      $script:countLabel.Text = $next.At.ToString('h:mm tt')
      $script:atLabel.Text = 'first prayer on this date'
    }
    if ($isToday -and $next.At -gt $now) {
      $allToday = @(Get-Today $now)
      $previous = $allToday | Where-Object { $_.At -lt $next.At } | Select-Object -Last 1
      if (-not $previous) {
        $previousRow = $script:table[$now.AddDays(-1).ToString('MM-dd')]
        if ($previousRow) { $previous = [pscustomobject]@{ At = $now.Date.AddDays(-1) + [TimeSpan]$previousRow[6] } }
      }
      if ($previous -and $next.At -gt $previous.At) {
        $span = ($next.At - $previous.At).TotalSeconds
        $elapsed = ($now - $previous.At).TotalSeconds
        $script:progressFill.Width = [Math]::Max(0, [Math]::Min($script:progressTrack.Width, [int]($script:progressTrack.Width * $elapsed / $span)))
      } else { $script:progressFill.Width = 0 }
    } else { $script:progressFill.Width = 0 }
  } elseif ($isToday) {
    $script:nameLabel.Text = 'All done'
    $script:countLabel.Text = '--:--:--'
    $script:atLabel.Text = "Today's prayers are complete"
    $script:progressFill.Width = 0
  }

  $actualNext = if ($isToday) { Get-NextPrayer $now } else { $null }
  $currentName = if ($actualNext) { $actualNext.Name } else { '' }
  for ($i = 0; $i -lt $script:prayerRows.Count; $i++) {
    $script:prayerRows[$i].NextMark.Visible = ($script:prayerRows[$i].Name.Text -eq $currentName)
  }
  if ($script:selectedPrayer -ge 0 -and $script:selectedPrayer -lt $script:prayerRows.Count) {
    $item = $script:displayItems[$script:selectedPrayer]
    $reminderText = if ($script:cfg.lead -eq 0) { 'at prayer time' } else { "$($script:cfg.lead) min before" }
    $script:detailLabel.Text = "$($item.Name)  ·  $($item.Time)  ·  Reminder: $reminderText"
  } elseif ($script:detailLabel) { $script:detailLabel.Text = 'Select a prayer to see its time and reminder details.' }
}
function Fill-Window {
  if (-not $script:form -or $script:form.IsDisposed) { return }
  $now = Now-LK
  if (-not $script:viewDate) { $script:viewDate = $now.Date }
  $script:displayDate = $now.Date
  $row = $script:table[$script:viewDate.ToString('MM-dd')]
  $asr = 3; if ($script:cfg.hanafi) { $asr = 4 }
  $items = @(@('Fajr',0), @('Sunrise',1), @('Luhr',2), @('Asr',$asr), @('Maghrib',5), @('Isha',6))
  $script:displayItems = @()
  for ($i = 0; $i -lt $items.Count; $i++) {
    $name = $items[$i][0]
    $at = if ($row) { $script:viewDate.Date + [TimeSpan]$row[$items[$i][1]] } else { $null }
    $time = if ($at) { $at.ToString('h:mm tt') } else { '--:--' }
    $script:displayItems += [pscustomobject]@{ Name = $name; Time = $time; At = $at }
    $script:prayerRows[$i].Name.Text = $name
    $script:prayerRows[$i].Time.Text = $time
    $script:prayerRows[$i].Panel.BackColor = if ($i -eq $script:selectedPrayer) {
      [System.Drawing.Color]::FromArgb(28, 58, 66)
    } else {
      [System.Drawing.Color]::FromArgb(17, 39, 47)
    }
    $tone = if ($name -eq 'Sunrise') { [System.Drawing.Color]::FromArgb(150, 175, 178) } else { [System.Drawing.Color]::FromArgb(230, 240, 238) }
    $script:prayerRows[$i].Name.ForeColor = $tone
    $script:prayerRows[$i].Time.ForeColor = $tone
  }
  if ($script:selectedPrayer -ge $items.Count) { $script:selectedPrayer = -1 }
  Update-NextLabel
}
function Set-SelectedPrayer([int]$index) {
  if ($index -lt 0 -or $index -ge $script:prayerRows.Count) { return }
  $script:selectedPrayer = $index
  for ($i = 0; $i -lt $script:prayerRows.Count; $i++) {
    $script:prayerRows[$i].Panel.BackColor = if ($i -eq $index) {
      [System.Drawing.Color]::FromArgb(28, 58, 66)
    } else {
      [System.Drawing.Color]::FromArgb(15, 39, 46)
    }
  }
  Update-NextLabel
}
function Test-Reminder {
  if ($script:cfg.sound) { [System.Media.SystemSounds]::Asterisk.Play() }
  $icon.ShowBalloonTip(6000, 'Prayer reminder test', 'This is a test notification.', 'Info')
}
function Update-SoundButton {
  if (-not $script:soundButton) { return }
  $script:soundButton.Text = if ($script:cfg.sound) { [string][char]0xE995 } else { [string][char]0xE992 }
  $script:soundButton.AccessibleName = if ($script:cfg.sound) { 'Sound on; click to mute' } else { 'Sound off; click to enable' }
  if ($script:tips) {
    $script:tips.SetToolTip($script:soundButton, $script:soundButton.AccessibleName)
  }
}
function Fill-FutureWindow {
  if (-not $script:futureForm -or $script:futureForm.IsDisposed) { return }
  $script:futureList.Items.Clear()
  $asr = 3; if ($script:cfg.hanafi) { $asr = 4 }
  for ($k = 0; $k -lt 30; $k++) {
    $date = $script:futurePicker.Value.Date.AddDays($k)
    $row = $script:table[$date.ToString('MM-dd')]
    if (-not $row) { continue }
    $item = $script:futureList.Items.Add($date.ToString('ddd d MMM'))
    $item.Tag = $date.Date
    foreach ($i in 0, 1, 2, $asr, 5, 6) {
      [void]$item.SubItems.Add(([DateTime]::Today + [TimeSpan]$row[$i]).ToString('h:mm tt'))
    }
    if ($date.Date -eq (Now-LK).Date) {
      $item.BackColor = [System.Drawing.Color]::FromArgb(233, 180, 76)
      $item.ForeColor = [System.Drawing.Color]::FromArgb(8, 26, 31)
    }
    elseif ($k % 2 -eq 0) {
      $item.BackColor = [System.Drawing.Color]::FromArgb(18, 48, 57)
      $item.ForeColor = [System.Drawing.Color]::FromArgb(230, 240, 238)
    }
    else { $item.ForeColor = [System.Drawing.Color]::FromArgb(230, 240, 238) }
  }
}
function Show-FutureWindow {
  if ($script:futureForm -and -not $script:futureForm.IsDisposed) {
    $script:futureForm.Activate()
    Fill-FutureWindow
    return
  }
  $hasOwner = [bool]($script:form -and -not $script:form.IsDisposed)
  $script:futureForm = New-Object System.Windows.Forms.Form -Property @{
    Text = 'Future prayer times - Colombo'; ClientSize = '590,350'
    StartPosition = $(if ($hasOwner) { 'CenterParent' } else { 'CenterScreen' })
    FormBorderStyle = 'FixedToolWindow'; MaximizeBox = $false; MinimizeBox = $false
    BackColor = [System.Drawing.Color]::FromArgb(8, 26, 31); Icon = $icon.Icon
  }
  $script:futurePicker = New-Object System.Windows.Forms.DateTimePicker -Property @{
    Dock = 'Top'; Format = 'Long'; Value = $(if ($script:viewDate) { $script:viewDate.Date } else { (Now-LK).Date })
    BackColor = [System.Drawing.Color]::FromArgb(15, 39, 46)
    ForeColor = [System.Drawing.Color]::FromArgb(243, 248, 246)
    CalendarMonthBackground = [System.Drawing.Color]::White
  }
  $script:futureList = New-Object System.Windows.Forms.ListView -Property @{
    View = 'Details'; FullRowSelect = $true; GridLines = $false; Dock = 'Fill'
    HideSelection = $false; MultiSelect = $false
    BackColor = [System.Drawing.Color]::FromArgb(15, 39, 46)
    ForeColor = [System.Drawing.Color]::FromArgb(230, 240, 238)
  }
  [void]$script:futureList.Columns.Add('Date', 112)
  foreach ($name in 'Fajr', 'Sunrise', 'Luhr', 'Asr', 'Maghrib', 'Isha') { [void]$script:futureList.Columns.Add($name, 77) }
  $script:futurePicker.add_ValueChanged({ Fill-FutureWindow })
  $script:futureList.add_DoubleClick({
    if ($script:futureList.SelectedItems.Count -gt 0) {
      $script:viewDate = [DateTime]$script:futureList.SelectedItems[0].Tag
      $script:selectedPrayer = -1
      if ($script:form -and -not $script:form.IsDisposed) {
        Fill-Window
        $script:form.Activate()
      } else {
        Show-Window
      }
      $script:futureForm.Close()
    }
  })
  $script:futureForm.add_KeyDown({ if ($_.KeyCode -eq [System.Windows.Forms.Keys]::Escape) { $script:futureForm.Close() } })
  $script:futureForm.KeyPreview = $true
  $script:futureForm.Controls.Add($script:futureList)
  $script:futureForm.Controls.Add($script:futurePicker)
  Fill-FutureWindow
  if ($hasOwner) { $script:futureForm.ShowDialog($script:form) | Out-Null }
  else { $script:futureForm.ShowDialog() | Out-Null }
}
function Show-Window {
  if ($script:form -and -not $script:form.IsDisposed) {
    $script:form.WindowState = 'Normal'
    $script:form.Activate()
    Fill-Window
    return
  }

  $dark = [System.Drawing.Color]::FromArgb(8, 22, 28)
  $surface = [System.Drawing.Color]::FromArgb(17, 39, 47)
  $raised = [System.Drawing.Color]::FromArgb(23, 49, 57)
  $teal = [System.Drawing.Color]::FromArgb(30, 93, 101)
  $gold = [System.Drawing.Color]::FromArgb(238, 186, 83)
  $ink = [System.Drawing.Color]::FromArgb(235, 243, 241)
  $muted = [System.Drawing.Color]::FromArgb(151, 176, 180)

  if (-not $script:viewDate) { $script:viewDate = (Now-LK).Date }
  $script:selectedPrayer = -1
  $script:form = New-Object System.Windows.Forms.Form -Property @{
    Text = 'Colombo prayer times'; ClientSize = '560,710'; StartPosition = 'CenterScreen'
    FormBorderStyle = 'FixedSingle'; MaximizeBox = $false; MinimizeBox = $false
    ShowInTaskbar = $true; BackColor = $dark; Icon = $icon.Icon
  }

  $top = New-Object System.Windows.Forms.Panel -Property @{
    Location = '0,0'; Size = '560,88'; BackColor = $dark
  }
  $title = New-Object System.Windows.Forms.Label -Property @{
    Text = 'Prayer dashboard'; Location = '22,12'; Size = '238,32'
    ForeColor = $ink; Font = New-Object System.Drawing.Font('Segoe UI', 17, [System.Drawing.FontStyle]::Bold)
  }
  $subtitle = New-Object System.Windows.Forms.Label -Property @{
    Text = 'COLOMBO  ·  ACJU ZONE 01'; Location = '24,47'; Size = '240,20'
    ForeColor = $muted; Font = New-Object System.Drawing.Font('Segoe UI', 9, [System.Drawing.FontStyle]::Bold)
  }
  $script:prevButton = New-Object System.Windows.Forms.Button -Property @{
    Text = '‹'; Location = '266,25'; Size = '30,30'; FlatStyle = 'Flat'
    BackColor = $surface; ForeColor = $ink; Font = New-Object System.Drawing.Font('Segoe UI', 15)
    Cursor = [System.Windows.Forms.Cursors]::Hand
  }
  $script:dateNavLabel = New-Object System.Windows.Forms.Label -Property @{
    Text = ''; Location = '300,26'; Size = '125,28'; TextAlign = 'MiddleCenter'
    ForeColor = $ink; Font = New-Object System.Drawing.Font('Segoe UI', 10, [System.Drawing.FontStyle]::Bold)
  }
  $script:nextButton = New-Object System.Windows.Forms.Button -Property @{
    Text = '›'; Location = '429,25'; Size = '30,30'; FlatStyle = 'Flat'
    BackColor = $surface; ForeColor = $ink; Font = New-Object System.Drawing.Font('Segoe UI', 15)
    Cursor = [System.Windows.Forms.Cursors]::Hand
  }
  $script:todayButton = New-Object System.Windows.Forms.Button -Property @{
    Text = 'Today'; Location = '466,25'; Size = '72,30'; FlatStyle = 'Flat'
    BackColor = $raised; ForeColor = $gold; Font = New-Object System.Drawing.Font('Segoe UI', 9, [System.Drawing.FontStyle]::Bold)
    Cursor = [System.Windows.Forms.Cursors]::Hand
  }
  foreach ($button in @($script:prevButton, $script:nextButton, $script:todayButton)) {
    $button.FlatAppearance.BorderSize = 0
    $top.Controls.Add($button)
  }
  $top.Controls.Add($title)
  $top.Controls.Add($subtitle)
  $top.Controls.Add($script:dateNavLabel)
  $script:form.Controls.Add($top)

  $hero = New-Object System.Windows.Forms.Panel -Property @{
    Location = '18,96'; Size = '524,158'; BackColor = $teal
  }
  $heroKicker = New-Object System.Windows.Forms.Label -Property @{
    Text = 'NEXT PRAYER'; Location = '20,14'; Size = '230,21'
    ForeColor = [System.Drawing.Color]::FromArgb(202, 224, 222)
    Font = New-Object System.Drawing.Font('Segoe UI', 9, [System.Drawing.FontStyle]::Bold)
  }
  $script:heroKicker = $heroKicker
  $script:nameLabel = New-Object System.Windows.Forms.Label -Property @{
    Text = ''; Location = '20,38'; Size = '215,45'; ForeColor = $gold
    Font = New-Object System.Drawing.Font('Segoe UI', 25, [System.Drawing.FontStyle]::Bold)
  }
  $script:countLabel = New-Object System.Windows.Forms.Label -Property @{
    Text = '--:--:--'; Location = '242,36'; Size = '260,47'; TextAlign = 'MiddleRight'
    ForeColor = $ink; Font = New-Object System.Drawing.Font('Segoe UI', 25, [System.Drawing.FontStyle]::Bold)
  }
  $script:atLabel = New-Object System.Windows.Forms.Label -Property @{
    Text = ''; Location = '21,84'; Size = '470,23'; ForeColor = $ink
    Font = New-Object System.Drawing.Font('Segoe UI', 10)
  }
  $script:progressTrack = New-Object System.Windows.Forms.Panel -Property @{
    Location = '21,124'; Size = '480,7'; BackColor = [System.Drawing.Color]::FromArgb(18, 64, 71)
  }
  $script:progressFill = New-Object System.Windows.Forms.Panel -Property @{
    Location = '0,0'; Size = '0,7'; BackColor = $gold
  }
  $script:progressTrack.Controls.Add($script:progressFill)
  foreach ($control in @($heroKicker, $script:nameLabel, $script:countLabel, $script:atLabel, $script:progressTrack)) {
    $hero.Controls.Add($control)
  }
  $script:form.Controls.Add($hero)

  $sectionTitle = New-Object System.Windows.Forms.Label -Property @{
    Text = 'TODAY''S PRAYERS'; Location = '22,267'; Size = '240,22'
    ForeColor = $muted; Font = New-Object System.Drawing.Font('Segoe UI', 9, [System.Drawing.FontStyle]::Bold)
  }
  $script:sectionTitle = $sectionTitle
  $script:form.Controls.Add($sectionTitle)
  $card = New-Object System.Windows.Forms.Panel -Property @{
    Location = '18,292'; Size = '524,294'; BackColor = $surface
  }
  $script:prayerRows = @()
  $prayerNames = @('Fajr', 'Sunrise', 'Luhr', 'Asr', 'Maghrib', 'Isha')
  for ($i = 0; $i -lt $prayerNames.Count; $i++) {
    $y = $i * 49
    $rowPanel = New-Object System.Windows.Forms.Panel -Property @{
      Location = "0,$y"; Size = "524,49"; BackColor = $surface; Tag = $i; Cursor = [System.Windows.Forms.Cursors]::Hand
    }
    $mark = New-Object System.Windows.Forms.Label -Property @{
      Text = 'NEXT'; Location = '16,14'; Size = '48,20'; TextAlign = 'MiddleCenter'
      ForeColor = $dark; BackColor = $gold; Font = New-Object System.Drawing.Font('Segoe UI', 7, [System.Drawing.FontStyle]::Bold)
      Visible = $false
    }
    $nameLabel = New-Object System.Windows.Forms.Label -Property @{
      Text = $prayerNames[$i]; Location = '76,1'; Size = '204,47'; TextAlign = 'MiddleLeft'
      ForeColor = $ink; Font = New-Object System.Drawing.Font('Segoe UI', 12); Tag = $i
      Cursor = [System.Windows.Forms.Cursors]::Hand
    }
    $timeLabel = New-Object System.Windows.Forms.Label -Property @{
      Text = '--:--'; Location = '288,1'; Size = '215,47'; TextAlign = 'MiddleRight'
      ForeColor = $ink; Font = New-Object System.Drawing.Font('Segoe UI', 12); Tag = $i
      Cursor = [System.Windows.Forms.Cursors]::Hand
    }
    $rowPanel.Controls.Add($mark)
    $rowPanel.Controls.Add($nameLabel)
    $rowPanel.Controls.Add($timeLabel)
    $rowPanel.add_Click({ Set-SelectedPrayer ([int]$this.Tag) })
    $nameLabel.add_Click({ Set-SelectedPrayer ([int]$this.Tag) })
    $timeLabel.add_Click({ Set-SelectedPrayer ([int]$this.Tag) })
    $rowPanel.add_MouseEnter({ if ([int]$this.Tag -ne $script:selectedPrayer) { $this.BackColor = [System.Drawing.Color]::FromArgb(24, 48, 56) } })
    $rowPanel.add_MouseLeave({ if ([int]$this.Tag -ne $script:selectedPrayer) { $this.BackColor = [System.Drawing.Color]::FromArgb(17, 39, 47) } })
    $card.Controls.Add($rowPanel)
    $script:prayerRows += [pscustomobject]@{ Panel = $rowPanel; Name = $nameLabel; Time = $timeLabel; NextMark = $mark }
    if ($i -lt $prayerNames.Count - 1) {
      $line = New-Object System.Windows.Forms.Panel -Property @{
        Location = "18,$($y + 48)"; Size = '488,1'; BackColor = [System.Drawing.Color]::FromArgb(37, 62, 68)
      }
      $rowPanel.Controls.Add($line)
    }
  }
  $script:form.Controls.Add($card)

  $script:detailLabel = New-Object System.Windows.Forms.Label -Property @{
    Text = 'Select a prayer to see its time and reminder details.'
    Location = '22,594'; Size = '516,22'; ForeColor = $muted
    Font = New-Object System.Drawing.Font('Segoe UI', 9)
  }
  $script:form.Controls.Add($script:detailLabel)

  $asrLabel = New-Object System.Windows.Forms.Label -Property @{
    Text = 'ASR'; Location = '22,627'; Size = '38,20'; ForeColor = $muted
    Font = New-Object System.Drawing.Font('Segoe UI', 8, [System.Drawing.FontStyle]::Bold)
  }
  $script:asrSelect = New-Object System.Windows.Forms.ComboBox -Property @{
    Location = '22,649'; Size = '105,28'; DropDownStyle = 'DropDownList'
    BackColor = $surface; ForeColor = $ink; FlatStyle = 'Flat'
  }
  [void]$script:asrSelect.Items.Add('Shafi')
  [void]$script:asrSelect.Items.Add('Hanafi')
  $script:asrSelect.SelectedIndex = if ($script:cfg.hanafi) { 1 } else { 0 }

  $leadLabel = New-Object System.Windows.Forms.Label -Property @{
    Text = 'REMINDER'; Location = '143,627'; Size = '82,20'; ForeColor = $muted
    Font = New-Object System.Drawing.Font('Segoe UI', 8, [System.Drawing.FontStyle]::Bold)
  }
  $script:leadSelect = New-Object System.Windows.Forms.ComboBox -Property @{
    Location = '143,649'; Size = '140,28'; DropDownStyle = 'DropDownList'
    BackColor = $surface; ForeColor = $ink; FlatStyle = 'Flat'
  }
  foreach ($label in 'At prayer time', '5 min before', '10 min before', '15 min before') { [void]$script:leadSelect.Items.Add($label) }
  $script:leadSelect.SelectedIndex = switch ([int]$script:cfg.lead) { 0 { 0 } 5 { 1 } 10 { 2 } 15 { 3 } default { 2 } }

  $script:soundButton = New-Object System.Windows.Forms.Button -Property @{
    Text = ''; Location = '300,646'; Size = '42,34'; FlatStyle = 'Flat'
    BackColor = $surface; ForeColor = $ink; Font = New-Object System.Drawing.Font('Segoe MDL2 Assets', 15)
    Cursor = [System.Windows.Forms.Cursors]::Hand
  }
  $testButton = New-Object System.Windows.Forms.Button -Property @{
    Text = 'Test'; Location = '350,646'; Size = '72,34'; FlatStyle = 'Flat'
    BackColor = $surface; ForeColor = $ink; Font = New-Object System.Drawing.Font('Segoe UI', 9)
    Cursor = [System.Windows.Forms.Cursors]::Hand
  }
  $futureButton = New-Object System.Windows.Forms.Button -Property @{
    Text = 'Planner  ›'; Location = '430,646'; Size = '108,34'; FlatStyle = 'Flat'
    BackColor = $teal; ForeColor = $ink; Font = New-Object System.Drawing.Font('Segoe UI', 9, [System.Drawing.FontStyle]::Bold)
    Cursor = [System.Windows.Forms.Cursors]::Hand
  }
  $futureButton.FlatAppearance.BorderSize = 0
  $testButton.FlatAppearance.BorderSize = 0
  $script:soundButton.FlatAppearance.BorderSize = 0
  $script:form.Controls.AddRange(@($asrLabel, $script:asrSelect, $leadLabel, $script:leadSelect, $script:soundButton, $testButton, $futureButton))
  $script:tips = New-Object System.Windows.Forms.ToolTip
  $script:tips.SetToolTip($script:prevButton, 'Previous day (Left Arrow)')
  $script:tips.SetToolTip($script:nextButton, 'Next day (Right Arrow)')
  $script:tips.SetToolTip($script:todayButton, 'Return to today (Home)')
  $script:tips.SetToolTip($futureButton, 'Browse and open a future date')
  $script:tips.SetToolTip($script:progressTrack, 'Progress through the current prayer interval')
  Update-SoundButton

  $script:prevButton.add_Click({ $script:viewDate = $script:viewDate.AddDays(-1); $script:selectedPrayer = -1; Fill-Window })
  $script:nextButton.add_Click({ $script:viewDate = $script:viewDate.AddDays(1); $script:selectedPrayer = -1; Fill-Window })
  $script:todayButton.add_Click({ $script:viewDate = (Now-LK).Date; $script:selectedPrayer = -1; Fill-Window })
  $futureButton.add_Click({ Show-FutureWindow })
  $testButton.add_Click({ Test-Reminder })
  $script:asrSelect.add_SelectedIndexChanged({
    if ($script:asrSelect.SelectedIndex -ge 0) {
      $script:cfg.hanafi = ($script:asrSelect.SelectedIndex -eq 1)
      Save-Cfg
      if ($script:hanafiMenu) { $script:hanafiMenu.Checked = $script:cfg.hanafi }
      Fill-Window
      if ($script:futureForm -and -not $script:futureForm.IsDisposed) { Fill-FutureWindow }
    }
  })
  $script:leadSelect.add_SelectedIndexChanged({
    if ($script:leadSelect.SelectedIndex -ge 0) {
      $script:cfg.lead = @(0, 5, 10, 15)[$script:leadSelect.SelectedIndex]
      Save-Cfg
      if ($leadMenu) {
        foreach ($option in $leadMenu.DropDownItems) { $option.Checked = ([int]$option.Tag -eq $script:cfg.lead) }
      }
      Update-NextLabel
    }
  })
  $script:soundButton.add_Click({
    $script:cfg.sound = -not $script:cfg.sound
    Save-Cfg
    Update-SoundButton
    if ($script:soundMenu) { $script:soundMenu.Checked = $script:cfg.sound }
  })
  $script:form.add_KeyDown({
    if ($_.KeyCode -eq [System.Windows.Forms.Keys]::Left) { $script:viewDate = $script:viewDate.AddDays(-1); $script:selectedPrayer = -1; Fill-Window }
    elseif ($_.KeyCode -eq [System.Windows.Forms.Keys]::Right) { $script:viewDate = $script:viewDate.AddDays(1); $script:selectedPrayer = -1; Fill-Window }
    elseif ($_.KeyCode -eq [System.Windows.Forms.Keys]::Home) { $script:viewDate = (Now-LK).Date; $script:selectedPrayer = -1; Fill-Window }
    elseif ($_.KeyCode -eq [System.Windows.Forms.Keys]::F2) { Show-FutureWindow }
  })
  $script:form.add_FormClosed({ $script:form = $null })

  Fill-Window
  $script:form.Show()
  $script:form.Activate()
}

$bmp = New-Object System.Drawing.Bitmap 32, 32
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$green = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(18, 110, 90))
$g.FillEllipse($green, 0, 0, 31, 31)
$g.FillEllipse([System.Drawing.Brushes]::Gold, 6, 6, 20, 20)
$g.FillEllipse($green, 12, 4, 18, 18)
$icon = New-Object System.Windows.Forms.NotifyIcon
$icon.Icon = [System.Drawing.Icon]::FromHandle($bmp.GetHicon())

$menu = New-Object System.Windows.Forms.ContextMenuStrip
function Add-Item($text, $action, $checked) {
  $item = $menu.Items.Add($text)
  $item.Checked = [bool]$checked
  $item.add_Click($action)
  $item
}
[void](Add-Item 'Open prayer times' { Show-Window })
[void](Add-Item 'Future prayer times' { Show-FutureWindow })
[void](Add-Item 'Test notification and sound' { Test-Reminder })
$script:hanafiMenu = Add-Item 'Hanafi Asr' {
  $this.Checked = -not $this.Checked
  $script:cfg.hanafi = $this.Checked
  Save-Cfg
  if ($script:form -and -not $script:form.IsDisposed) {
    $script:asrSelect.SelectedIndex = if ($this.Checked) { 1 } else { 0 }
    Fill-Window
  }
} $script:cfg.hanafi
$leadMenu = $menu.Items.Add('Remind me before')
foreach ($min in 0, 5, 10, 15) {
  $label = "$min minutes"; if ($min -eq 0) { $label = 'Only at prayer time' }
  $sub = $leadMenu.DropDownItems.Add($label)
  $sub.Tag = $min; $sub.Checked = ($script:cfg.lead -eq $min)
   $sub.add_Click({
     foreach ($o in $leadMenu.DropDownItems) { $o.Checked = $false }
     $this.Checked = $true
     $script:cfg.lead = $this.Tag
     Save-Cfg
     if ($script:form -and -not $script:form.IsDisposed) {
       $script:leadSelect.SelectedIndex = switch ([int]$this.Tag) { 0 { 0 } 5 { 1 } 10 { 2 } 15 { 3 } default { 2 } }
       Update-NextLabel
     }
   })
 }
$script:soundMenu = Add-Item 'Sound' {
  $this.Checked = -not $this.Checked
  $script:cfg.sound = $this.Checked
  Save-Cfg
  if ($script:form -and -not $script:form.IsDisposed) { $script:cfg.sound = $this.Checked; Update-SoundButton }
} $script:cfg.sound
[void](Add-Item 'Start with Windows' { $this.Checked = -not $this.Checked; $script:cfg.startup = $this.Checked; Save-Cfg; Set-Startup } $script:cfg.startup)
[void](Add-Item 'Update times now' {
  $msg = 'Could not update. Still using the saved times.'; if (Update-Times) { $msg = 'Times checked and up to date.' }
  if ($script:form -and -not $script:form.IsDisposed) { Fill-Window }
  $icon.ShowBalloonTip(5000, 'Prayer reminder', $msg, 'Info') })
[void](Add-Item 'Exit' { $script:run = $false })
$icon.ContextMenuStrip = $menu
$icon.add_MouseClick({ if ($_.Button -eq 'Left') { Show-Window } })
$icon.Visible = $true
Set-Startup
$icon.ShowBalloonTip(5000, 'Prayer reminder', 'Running. Right-click the green icon to manage it.', 'Info')

$sent = @{}
$script:run = $true
$nextTry = Get-Date
$script:observedDate = (Now-LK).Date
while ($script:run) {
  $now = Now-LK
  if ($script:observedDate -ne $now.Date) {
    $followToday = [bool]($script:viewDate -and $script:viewDate.Date -eq $script:observedDate)
    $script:observedDate = $now.Date
    if ($followToday -and $script:form -and -not $script:form.IsDisposed) {
      $script:viewDate = $now.Date
      Fill-Window
    }
  }
  if ((Get-Date) -ge $nextTry) {
    $nextTry = (Get-Date).AddHours(6)
    $last = [DateTime]::MinValue
    if ($script:cfg.checked) { $last = [DateTime]$script:cfg.checked }
    if (((Get-Date) - $last).TotalDays -ge 7) { [void](Update-Times) }
  }
  $today = @(Get-Today $now)
  foreach ($prayer in $today) {
    foreach ($lead in @($script:cfg.lead, 0 | Select-Object -Unique)) {
      $late = ($now - $prayer.At.AddMinutes(-$lead)).TotalSeconds
      $key = "$($prayer.Name)|$($prayer.At)|$lead"
      if ($late -ge 0 -and $late -lt 120 -and -not $sent[$key]) {
        $sent[$key] = $true
        $title = "$($prayer.Name) time"; if ($lead) { $title = "$($prayer.Name) in $lead minutes" }
        if ($script:cfg.sound) { [System.Media.SystemSounds]::Exclamation.Play() }
        $icon.ShowBalloonTip(10000, $title, $prayer.At.ToString('h:mm tt'), 'Info')
      }
    }
  }
  $next = $today | Where-Object { $_.At -gt $now } | Select-Object -First 1
  if (-not $next) { $next = Get-NextPrayer $now }
  if ($next) { $icon.Text = '{0} at {1:h:mm tt}' -f $next.Name, $next.At } else { $icon.Text = 'Prayer reminder' }
  Update-NextLabel
  # Refresh the countdown once per second while continuing to pump tray/window events.
  for ($n = 0; $n -lt 5 -and $script:run; $n++) { [System.Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 200 }
}
$icon.Dispose()
