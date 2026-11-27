import 'package:flutter/material.dart';
import 'student_home_dashboard.dart';

class UniversitySetupScreen extends StatefulWidget {
  const UniversitySetupScreen({super.key});

  @override
  State<UniversitySetupScreen> createState() =>
      _UniversitySetupScreenState();
}

class _UniversitySetupScreenState extends State<UniversitySetupScreen> {
  final TextEditingController searchController = TextEditingController();

  String? selectedUniversity;

  final List<Map<String, String>> universities = [
    {
      'name': 'LJ University',
      'code': 'LJU',
      'city': 'Ahmedabad, Gujarat',
    },
    {
      'name': 'Gujarat University',
      'code': 'GU',
      'city': 'Ahmedabad, Gujarat',
    },
    {
      'name': 'Nirma University',
      'code': 'NU',
      'city': 'Ahmedabad, Gujarat',
    },
    {
      'name': 'Ahmedabad University',
      'code': 'AU',
      'city': 'Ahmedabad, Gujarat',
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Map<String, String>> get filteredUniversities {
    final search = searchController.text.trim().toLowerCase();

    if (search.isEmpty) {
      return universities;
    }

    return universities.where((university) {
      final name = university['name']!.toLowerCase();
      final code = university['code']!.toLowerCase();
      final city = university['city']!.toLowerCase();

      return name.contains(search) ||
          code.contains(search) ||
          city.contains(search);
    }).toList();
  }

  // SELECT UNIVERSITY
  void selectUniversity(String university) {
    setState(() {
      selectedUniversity = university;
    });
  }

  // CONTINUE TO HOME
  void continueToCommunity() {
    if (selectedUniversity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your university first.'),
        ),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const StudentHomeDashboard(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FF),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 520,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 28,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [

                    // BACK BUTTON
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Color(0xFF00236F),
                        ),
                        label: const Text(
                          'Back',
                          style: TextStyle(
                            color: Color(0xFF00236F),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // STEP BADGE
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE2E7FF),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Text(
                          'Step 2 of 2: Join Community',
                          style: TextStyle(
                            color: Color(0xFF00236F),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // TITLE
                    const Text(
                      'Select Your University',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF131B2E),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // SUBTITLE
                    const Text(
                      'Connect with peers, faculties & curated course material',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.5,
                        color: Color(0xFF444651),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // SEARCH
                    TextField(
                      controller: searchController,
                      onChanged: (_) {
                        setState(() {});
                      },
                      decoration: InputDecoration(
                        hintText: 'Search by name, code or city...',
                        hintStyle: const TextStyle(
                          color: Color(0xFF757682),
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: Color(0xFF444651),
                        ),
                        suffixIcon:
                        searchController.text.isNotEmpty
                            ? IconButton(
                          onPressed: () {
                            searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close),
                        )
                            : null,
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: Color(0xFFC5C5D3),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: Color(0xFFC5C5D3),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: Color(0xFF00236F),
                            width: 2,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 26),

                    // POPULAR
                    const Text(
                      'Popular in Gujarat',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF131B2E),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // FILTER CHIPS
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _filterChip('Ahmedabad'),
                          const SizedBox(width: 8),
                          _filterChip('Gujarat'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    // UNIVERSITY LIST
                    if (filteredUniversities.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(30),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFFE2E7FF),
                          ),
                        ),
                        child: const Column(
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 45,
                              color: Color(0xFF757682),
                            ),
                            SizedBox(height: 12),
                            Text(
                              'No university found',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Try another university name, code or city.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFF757682),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ...filteredUniversities.map(
                            (university) {
                          final name = university['name']!;
                          final code = university['code']!;
                          final city = university['city']!;

                          final isSelected =
                              selectedUniversity == name;

                          return _universityCard(
                            name: name,
                            code: code,
                            city: city,
                            isSelected: isSelected,
                            onTap: () {
                              selectUniversity(name);
                            },
                          );
                        },
                      ),

                    const SizedBox(height: 24),

                    // SELECTED UNIVERSITY
                    if (selectedUniversity != null)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE2E7FF),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle,
                              color: Color(0xFF006398),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Selected University',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF444651),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    selectedUniversity!,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF00236F),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 24),

                    // JOIN BUTTON
                    SizedBox(
                      height: 54,
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: continueToCommunity,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00236F),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Join University Community',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    const Text(
                      'You can change your university later from your profile settings.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF757682),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // FILTER CHIP
  Widget _filterChip(String text) {
    return ActionChip(
      label: Text(text),
      onPressed: () {
        searchController.text = text;
        setState(() {});
      },
      backgroundColor: const Color(0xFFE2E7FF),
      side: BorderSide.none,
      labelStyle: const TextStyle(
        color: Color(0xFF00236F),
        fontWeight: FontWeight.w600,
      ),
    );
  }

  // UNIVERSITY CARD
  Widget _universityCard({
    required String name,
    required String code,
    required String city,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF00236F)
                    : const Color(0xFFE2E7FF),
                width: isSelected ? 2.5 : 1,
              ),
            ),
            child: Row(
              children: [

                // UNIVERSITY ICON
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E7FF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.account_balance,
                    color: Color(0xFF00236F),
                    size: 27,
                  ),
                ),

                const SizedBox(width: 14),

                // UNIVERSITY DETAILS
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF131B2E),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '$code • $city',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF757682),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // SELECTION ICON
                Icon(
                  isSelected
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  size: isSelected ? 26 : 24,
                  color: isSelected
                      ? const Color(0xFF006398)
                      : const Color(0xFF757682),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}