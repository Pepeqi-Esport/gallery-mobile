import 'package:gallery/app/utils/locale/app_locale.dart';
import 'package:gallery/app/utils/locale/calendar/ops/base.dart';
import 'package:gallery/app/utils/locale/calendar/ops/gregorian.dart';

extension ExtraCalendar on ACalendar {
  int get maxDaysInYear => 366;

  int get maxDaysInMonth => 31;

  CalendarOps get ops => GregorianCalendarOps.instance;
}
