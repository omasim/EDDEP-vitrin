/// Small date and time helpers for the parent screens.
String two(int value) => value.toString().padLeft(2, '0');

String formatMinutes(int minutes) =>
    '${two(minutes ~/ 60)}:${two(minutes % 60)}';

String formatDateTime(DateTime time) =>
    '${two(time.day)}.${two(time.month)}.${time.year} ${two(time.hour)}:${two(time.minute)}';
