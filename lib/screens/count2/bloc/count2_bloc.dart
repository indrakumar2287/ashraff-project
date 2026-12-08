import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'count2_event.dart';
part 'count2_state.dart';

class Count2Bloc extends Bloc<Count2Event, Count2State> {
  Count2Bloc() : super(Count2InitialState()) {
    // on<Count2Event>((event, emit) {
    //   // TODO: implement event handler
    // });

    on<IncreamentEvent>((event, emit) {
      emit(Count2IncrementedState(state.count + 1));
    });

    on<DecementEvent>((event, emit) {
       emit(Count2DecrementedState(state.count - 1));
      // emit(Count2State(count: state.count - 1));
    });

    on<ResetEvent>((event, emit) {
      emit(Count2ResetState());
    });
  }
}
