import 'package:flutter/material.dart';
import 'data_service.dart';
import 'user.dart';
import 'user_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final DataService _dataService = DataService();
  final _formKey = GlobalKey<FormState>();
  final _nameCtl = TextEditingController();
  final _jobCtl = TextEditingController();

  String _result = '-';

  List<User> _users = [];

  // Variabel untuk menyimpan hasil POST
  UserCreate? usCreate;

  // Variabel untuk menyimpan hasil PUT
  UserUpdate? usUpdate;

  @override
  void dispose() {
    _nameCtl.dispose();
    _jobCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('REST API (DIO)'),
      ),
      body: Form(
        key: _formKey,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _nameCtl,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: 'Name',
                  suffixIcon: IconButton(
                    onPressed: _nameCtl.clear,
                    icon: const Icon(Icons.clear),
                  ),
                ),
              ),
              const SizedBox(height: 8.0),

              TextField(
                controller: _jobCtl,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: 'Job',
                  suffixIcon: IconButton(
                    onPressed: _jobCtl.clear,
                    icon: const Icon(Icons.clear),
                  ),
                ),
              ),
              const SizedBox(height: 8.0),

              // Tombol GET, POST, PUT, DELETE
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        final res = await _dataService.getUsers();

                        if (res != null) {
                          setState(() {
                            _result = res.toString();
                            usCreate = null;
                            usUpdate = null;
                          });
                        } else {
                          displaySnackbar('Failed to get data');
                        }
                      },
                      child: const Text('GET'),
                    ),
                  ),
                  const SizedBox(width: 8.0),

                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_nameCtl.text.isEmpty ||
                            _jobCtl.text.isEmpty) {
                          displaySnackbar('Semua field harus diisi');
                          return;
                        }

                        final postModel = UserCreate(
                          name: _nameCtl.text,
                          job: _jobCtl.text,
                        );

                        final res =
                            await _dataService.postUser(postModel);

                        if (res != null) {
                          setState(() {
                            _result = res.toString();
                            usCreate = res;
                            usUpdate = null;
                          });

                          _nameCtl.clear();
                          _jobCtl.clear();
                        } else {
                          displaySnackbar('Failed to post data');
                        }
                      },
                      child: const Text('POST'),
                    ),
                  ),
                  const SizedBox(width: 8.0),

                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_nameCtl.text.isEmpty ||
                            _jobCtl.text.isEmpty) {
                          displaySnackbar('Semua field harus diisi');
                          return;
                        }

                        final res = await _dataService.putUser(
                          '3',
                          _nameCtl.text,
                          _jobCtl.text,
                        );

                        if (res != null) {
                          setState(() {
                            _result = res.toString();
                            usUpdate = res;
                            usCreate = null;
                          });

                          _nameCtl.clear();
                          _jobCtl.clear();
                        } else {
                          displaySnackbar('Failed to update data');
                        }
                      },
                      child: const Text('PUT'),
                    ),
                  ),
                  const SizedBox(width: 8.0),

                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        final res =
                            await _dataService.deleteUser('4');

                        if (res != null) {
                          setState(() {
                            _result = res.toString();
                            usCreate = null;
                            usUpdate = null;
                          });
                        } else {
                          displaySnackbar('Failed to delete data');
                        }
                      },
                      child: const Text('DELETE'),
                    ),
                  ),
                ],
              ),

              // Tombol Model Class User dan Reset
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        final users =
                            await _dataService.getUserModel();

                        if (users == null) {
                          displaySnackbar('Failed to get data');
                          return;
                        }

                        setState(() {
                          _users = users.toList();
                          usCreate = null;
                          usUpdate = null;
                        });
                      },
                      child: const Text('Model Class User Example'),
                    ),
                  ),
                  const SizedBox(width: 8.0),

                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _result = '-';
                        _users.clear();
                        usCreate = null;
                        usUpdate = null;
                      });
                    },
                    child: const Text('Reset'),
                  ),
                ],
              ),

              const SizedBox(height: 8.0),

              const Text(
                'Result',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20.0,
                ),
              ),

              const SizedBox(height: 8.0),

              Expanded(
                child: _users.isEmpty
                    ? Text(_result)
                    : _buildListUser(),
              ),

              // Menampilkan hasil POST atau PUT
              hasilCard(context),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Method untuk menampilkan daftar User
  Widget _buildListUser() {
    return ListView.separated(
      itemBuilder: (context, index) {
        final user = _users[index];

        return Card(
          child: ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(20.0),
              child: Image.network(user.avatar),
            ),
            title: Text('${user.firstName} ${user.lastName}'),
            subtitle: Text(user.email),
          ),
        );
      },
      separatorBuilder: (context, index) =>
          const SizedBox(height: 10.0),
      itemCount: _users.length,
    );
  }

  // Method untuk menampilkan hasil POST atau PUT
  Widget hasilCard(BuildContext context) {
    if (usCreate != null) {
      return UserCard(
        usrCreate: usCreate!,
      );
    } else if (usUpdate != null) {
      return UserUpdateCard(
        usrUpdate: usUpdate!,
      );
    } else {
      return const Text('no data');
    }
  }

  // Method untuk menampilkan Snackbar
  dynamic displaySnackbar(String msg) {
    return ScaffoldMessenger.of(context)
        .showSnackBar(
          SnackBar(content: Text(msg)),
        );
  }
}
