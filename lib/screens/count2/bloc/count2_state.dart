part of 'count2_bloc.dart';

@immutable
sealed class Count2State {
  final int count;
  Count2State(this.count);
}

class Count2InitialState extends Count2State {
  Count2InitialState() : super(0);
}

class Count2IncrementedState extends Count2State {
  Count2IncrementedState(int count) : super(count);
}

class Count2DecrementedState extends Count2State {
  Count2DecrementedState(int count) : super(count);
}

class Count2ResetState extends Count2State {
  Count2ResetState() : super(0);
}
