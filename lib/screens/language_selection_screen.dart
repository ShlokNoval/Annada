import 'quick_tour.dart';
import 'farm_picker.dart';
import 'package:flutter/material.dart';

import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../main.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  String? _previewLanguage;

  @override
  Widget build(BuildContext context) {
    final selectedLanguage =
        _previewLanguage ?? Localizations.localeOf(context).languageCode;
    return Localizations.override(
        context: context,
        locale: Locale(selectedLanguage),
        child: Builder(
            builder: (context) => Scaffold(
                  backgroundColor: Colors.white,
                  body: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Title
                        Text(
                          AppLocalizations.of(context)!.selectLanguage,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 40),

                        // Dropdown
                        FarmPicker<String>(
                          value: selectedLanguage,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                                value: 'en', child: Text('English (English)')),
                            DropdownMenuItem(
                                value: 'hi', child: Text('Hindi (हिंदी)')),
                            DropdownMenuItem(
                                value: 'mr', child: Text('Marathi (मराठी)')),
                            DropdownMenuItem(
                                value: 'gu', child: Text('Gujarati (ગુજરાતી)')),
                            DropdownMenuItem(
                                value: 'pa', child: Text('Punjabi (ਪੰਜਾਬੀ)')),
                            DropdownMenuItem(
                                value: 'bn', child: Text('Bengali (বাংলা)')),
                            DropdownMenuItem(
                                value: 'ta', child: Text('Tamil (தமிழ்)')),
                            DropdownMenuItem(
                                value: 'te', child: Text('Telugu (తెలుగు)')),
                            DropdownMenuItem(
                                value: 'kn', child: Text('Kannada (ಕನ್ನಡ)')),
                            DropdownMenuItem(
                                value: 'ml', child: Text('Malayalam (മലയാളം)')),
                            DropdownMenuItem(
                                value: 'or', child: Text('Odia (ଓଡ଼ିଆ)')),
                            DropdownMenuItem(
                                value: 'as', child: Text('Assamese (অসমীয়া)')),
                            DropdownMenuItem(
                                value: 'ur', child: Text('Urdu (اردو)')),
                            DropdownMenuItem(
                                value: 'sa',
                                child: Text('Sanskrit (संस्कृतम्)')),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _previewLanguage = value;
                            });
                          },
                        ),

                        const SizedBox(height: 40),

                        // Continue Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: () async {
                              await MyApp.of(context)!
                                  .setLocale(selectedLanguage);
                              if (!context.mounted) return;

                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const QuickTour(),
                                ),
                              );
                            },
                            child: Text(
                              AppLocalizations.of(context)!.continueButton,
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )));
  }
}
