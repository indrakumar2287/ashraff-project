import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:shopping_app/screens/count/cubit/count_cubit.dart';

class CounterScreen extends StatelessWidget {
  const CounterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Counter")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {
                    context.read<CountCubit>().decrement();
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.black),
                    ),
                    child: Icon(Icons.remove, color: Colors.black),
                  ),
                ),
    
                BlocBuilder<CountCubit, CountState>(
                  builder: (context, state) {
                    return Text("${state.count}");
                  },
                ).paddingSymmetric(horizontal: 10),
    
                GestureDetector(
                  onTap: () {
                    context.read<CountCubit>().increament();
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
                context.read<CountCubit>().reset();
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
