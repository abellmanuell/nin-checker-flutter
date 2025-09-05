import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: Citizen());
  }
}

class Citizen extends StatefulWidget {
  const Citizen({super.key});

  @override
  State<Citizen> createState() => _CitizenState();
}

class _CitizenState extends State<Citizen> {
  Future<Map<String, dynamic>>? citizenFuture;

  final ninController = TextEditingController();
  final dayController = TextEditingController();
  final monthController = TextEditingController();
  final yearController = TextEditingController();

  Future<Map<String, dynamic>> getCitizen({
    required String nin,
    required String day,
    required String month,
    required String year,
  }) async {
    try {
      final token = await http.post(
        Uri.parse(
          "https://passport.immigration.gov.ng:8443/ngnPassport/v1/auth/serverToken",
        ),
      );

      final res = jsonDecode(token.body);

      if (res["responseCode"] != 200) {
        throw "Unexpected error occured (token).";
      }

      final bearerToken = res["bearerToken"];

      final citizen = await http.post(
        Uri.parse(
          "https://passport.immigration.gov.ng:8443/ngnPassport/v2/application/validateNIN",
        ),
        body: jsonEncode({
          "applyingFor": "FRESH",
          "dateOfBirth": "$day/$month/$year",
          "dateOfBirthDay": day,
          "dateOfBirthMonth": month,
          "dateOfBirthYear": year,
          "nin": nin,
        }),
        headers: {
          "Content-Type": "application/json",
          "Application_crest": bearerToken,
        },
      );

      final result = jsonDecode(citizen.body);

      if (result["responseCode"] != 200) {
        throw "Unexpected error occured (validation).";
      }

      return result["details"]; // ✅ only return "details" part
    } catch (e) {
      throw e.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("NIN Checker")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: citizenFuture == null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Enter your NIN",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  TextField(
                    controller: ninController,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[200],
                      hintText: "National Identity Number",
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Date of Birth",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  TextField(
                    controller: dayController,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[200],
                      hintText: "Day",
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: monthController,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[200],
                      hintText: "Month",
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: yearController,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[200],
                      hintText: "Year",
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        citizenFuture = getCitizen(
                          nin: ninController.text,
                          day: dayController.text,
                          month: monthController.text,
                          year: yearController.text,
                        );
                      });
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.black,
                      minimumSize: const Size(double.infinity, 60),
                    ),
                    child: const Text(
                      "Check Now",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              )
            : FutureBuilder<Map<String, dynamic>>(
                future: citizenFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text("Error: ${snapshot.error}"));
                  }

                  final data = snapshot.data!;
                  return ListView(
                    children: [
                      Text("Title: ${data['title']}"),
                      Text("First Name: ${data['firstName']}"),
                      Text("Last Name: ${data['lastName']}"),
                      Text("Middle Name: ${data['middleName']}"),
                      Text("Sex: ${data['gender']}"),
                      Text("Marital Status: ${data['maritalStatus']}"),
                      Text("Date of Birth: ${data['dateOfBirth']}"),
                      Text("Place of Birth: ${data['placeOfBirth']}"),
                      Text(
                        data["stateOfOrigin"] != ""
                            ? "State Of Origin: ${data['stateOfOrigin']}"
                            : "State Of Origin: Nil",
                      ),
                      Text("Country Of Birth: ${data['countryOfBirth']}"),
                      Text(
                        data['emailId'] != ""
                            ? "Email: ${data['emailId']}"
                            : "Email: Nil",
                      ),
                      Text("Occupation: ${data['occupation']}"),
                      const SizedBox(height: 20),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            citizenFuture = null; // back to form
                          });
                        },
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.grey[800],
                          minimumSize: const Size(double.infinity, 60),
                        ),
                        child: const Text(
                          "Back",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}
