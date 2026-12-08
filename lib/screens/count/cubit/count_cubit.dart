import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'count_state.dart';

class CountCubit extends Cubit<CountState> {
  CountCubit() : super(CountState(count: 0));


  void increament(){
    emit(CountState(count: state.count + 1)) ; 
  }

    void decrement(){
    emit(CountState(count: state.count - 1)) ; 
  }

      void reset(){
    emit(CountState(count: 0)) ; 
  }

}
