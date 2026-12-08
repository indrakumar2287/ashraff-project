part of 'count2_bloc.dart';

@immutable
sealed class Count2Event {}


class IncreamentEvent extends Count2Event {}

class DecementEvent extends Count2Event {}

class ResetEvent extends Count2Event {}
