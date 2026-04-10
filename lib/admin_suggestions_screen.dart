import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminSuggestionsScreen extends StatelessWidget {
  const AdminSuggestionsScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Customer Suggestions"),
      ),

      body: StreamBuilder<QuerySnapshot>(

        stream: FirebaseFirestore.instance
            .collection('suggestions')
            .orderBy('timestamp', descending: true)
            .snapshots(),

        builder: (context, snapshot) {

          if(!snapshot.hasData){
            return const Center(
                child: CircularProgressIndicator());
          }

          var suggestions = snapshot.data!.docs;

          if(suggestions.isEmpty){
            return const Center(
              child: Text("No Suggestions Yet"),
            );
          }

          return ListView.builder(

            itemCount: suggestions.length,

            itemBuilder: (context, index){

              var data =
              suggestions[index].data()
              as Map<String,dynamic>;

              return Card(

                margin: const EdgeInsets.all(10),

                child: ListTile(

                  title: Text(data['type']),

                  subtitle: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [

                      const SizedBox(height:5),

                      Text(data['message']),

                      const SizedBox(height:5),

                      Text(
                        data['userEmail'],
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      )

                    ],
                  ),

                ),
              );
            },

          );
        },

      ),
    );
  }
}