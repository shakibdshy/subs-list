# Subs List

Subs List is a local-first subscription tracker. This glossary defines the user-facing domain language used in the app; implementation details live in the design spec.

## Language

**Subscription**:
A recurring service the user is tracking, defined by a price, billing cycle, and renewal schedule.
_Avoid_: Plan, recurring payment, item

**Base Currency**:
The single currency in which all subscription prices and totals are displayed.
_Avoid_: Display currency, default currency

**Category**:
An optional user-defined label for grouping subscriptions. Categories are free text, compared case-insensitively, and have no separate management screen.
_Avoid_: Tag, group, folder

**Billing Cycle**:
The rule that determines how often a subscription renews, expressed as an interval count and unit.
_Avoid_: Frequency, period, plan interval

**Anchor Date**:
The calendar date from which a subscription's billing cycle is counted. Editing the cycle or next renewal date makes the displayed next renewal date the new anchor.
_Avoid_: Start date, created date

**Next Renewal Date**:
The local calendar date of a subscription's next scheduled renewal. It advances automatically for active and paused subscriptions and is absent for canceled subscriptions.
_Avoid_: Due date, expiry date, billing date

**Renewal Reminder**:
A local notification or in-app indicator that a subscription renewal is approaching, triggered relative to the next renewal date and the reminder lead time.
_Avoid_: Alert, ping, due date

**Reminder Lead Time**:
The number of days before a subscription's next renewal that its reminder becomes active. Zero means the renewal day.
_Avoid_: Notice period, reminder offset, advance notice

**Due Soon**:
The in-app state of an active subscription whose reminders are enabled and whose reminder lead time window has started, lasting from that day through the next renewal date inclusive.
_Avoid_: Upcoming, overdue

**Active**:
A subscription that is currently tracked, counts toward totals, and is eligible for renewal reminders.
_Avoid_: Subscribed, enabled

**Paused**:
A subscription temporarily excluded from totals and reminders whose billing cycle continues to advance; resuming shows its next future renewal.
_Avoid_: Suspended, on hold, frozen

**Canceled**:
A subscription that has ended. It has no next renewal date, is excluded from totals and reminders, and requires a new next renewal date to be reactivated.
_Avoid_: Cancelled, inactive, archived

**Deleted**:
A subscription that has been permanently removed from the app.
_Avoid_: Removed, archived, canceled

**Monthly Equivalent**:
A subscription's price normalized to a one-month cost according to its billing cycle.
_Avoid_: Monthly cost, month rate

**Yearly Equivalent**:
A subscription's price normalized to a one-year cost according to its billing cycle.
_Avoid_: Annual cost, annualized price

**Monthly Total**:
The sum of the monthly equivalents of all active subscriptions.
_Avoid_: Monthly spend (when referring to the total)

**Yearly Total**:
The sum of the yearly equivalents of all active subscriptions.
_Avoid_: Annual spend (when referring to the total)
