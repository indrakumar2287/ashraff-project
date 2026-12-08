

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:shopping_app/screens/count2/bloc/count2_bloc.dart';


class Count2Screen extends StatelessWidget {
  const Count2Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Counter 2")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {
                   context.read<Count2Bloc>().add(DecementEvent()) ;
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.black),
                    ),
                    child: Icon(Icons.remove, color: Colors.black),
                  ),
                ),
    
                BlocBuilder<Count2Bloc, Count2State>(
                  builder: (context, state) {
                    print("State >> ${state}") ;
                    print("State Count>> ${state.count}") ;


                    if(state is Count2InitialState){
                      return Text("Initial > ${state.count}");
                    }

                     if(state is Count2IncrementedState){
                      return Text("Increment > ${state.count}");
                    }
                    if(state is Count2DecrementedState){
                      return Text("Count2DecrementedState > ${state.count}");
                    }

                    return Text("${state.count}");
                  },
                ).paddingSymmetric(horizontal: 10),
    
                GestureDetector(
                  onTap: () {
                    // context.read<CountCubit>().increament();
                    context.read<Count2Bloc>().add(IncreamentEvent()) ;
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.black),
                    ),
                    child: Icon(Icons.add, color: Colors.black),
                  ),
                ),
              ],
            ),
    
            GestureDetector(
              onTap: () {
               context.read<Count2Bloc>().add(ResetEvent()) ;
              },
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.black),
                ),
                child: Icon(Icons.refresh, color: Colors.black),
              ),
            ).paddingAll(20),
          ],
        ).paddingAll(10),
      ),
    );
  }
}
