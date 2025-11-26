import 'package:flutter/material.dart';
import '../auth/login_screen.dart';
import 'edit_profile_screen.dart';

class CustomerProfileScreen extends StatefulWidget {
  final String name;
  final String email;
  final Function(int)? onTabChange; // Callback to change dashboard tab

  const CustomerProfileScreen({
    super.key,
    required this.name,
    required this.email,
    this.onTabChange,
  });

  @override
  State<CustomerProfileScreen> createState() => _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends State<CustomerProfileScreen> {
  late String _name;
  late String _email;

  @override
  void initState() {
    super.initState();
    _name = widget.name;
    _email = widget.email;
  }

  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to logout?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()));
            },
            child: const Text("Logout"),
          ),
        ],
      ),
    );
  }

  void _openFeedbackDialog() {
    final TextEditingController feedbackController = TextEditingController();
    double rating = 5.0;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Feedback & Ratings"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: feedbackController,
              maxLines: 3,
              decoration:
                  const InputDecoration(labelText: "Enter your feedback"),
            ),
            const SizedBox(height: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Rating:"),
                const SizedBox(height: 6),
                // Star Row on new line
                StatefulBuilder(
                  builder: (context, setStateStar) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (index) {
                        return IconButton(
                          icon: Icon(
                            Icons.star,
                            color: rating > index
                                ? Colors.amber
                                : Colors.grey[300],
                          ),
                          onPressed: () {
                            setStateStar(() => rating = (index + 1).toDouble());
                          },
                          iconSize: 32,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          splashRadius: 20,
                        );
                      }),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.pinkAccent),
            onPressed: () {
              // TODO: Save feedbackController.text and rating somewhere
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text("Thank you for your feedback!")));
            },
            child: const Text("Submit"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: Column(
            children: [
              const CircleAvatar(
                radius: 50,
                backgroundColor: Colors.pinkAccent,
                child: Icon(Icons.person, size: 50, color: Colors.white),
              ),
              const SizedBox(height: 20),
              Text(_name,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text(_email),
            ],
          ),
        ),
        const SizedBox(height: 30),
        Card(
          child: ListTile(
            leading: const Icon(Icons.edit, color: Colors.pinkAccent),
            title: const Text("Edit Profile"),
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditProfileScreen(name: _name, email: _email),
                ),
              );
              if (result != null) {
                setState(() {
                  _name = result['name'];
                  _email = result['email'];
                });
              }
            },
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.feedback, color: Colors.pinkAccent),
            title: const Text("Feedback & Ratings"),
            onTap: _openFeedbackDialog,
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.shopping_bag, color: Colors.pinkAccent),
            title: const Text("My Orders"),
            onTap: () {
              if (widget.onTabChange != null) widget.onTabChange!(1);
            },
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.local_offer, color: Colors.pinkAccent),
            title: const Text("Offers & Coupons"),
            onTap: () {
              if (widget.onTabChange != null) widget.onTabChange!(2);
            },
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: () => _logout(context),
          style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              minimumSize: const Size(double.infinity, 50)),
          icon: const Icon(Icons.logout),
          label: const Text("Logout"),
        ),
      ],
    );
  }
}
