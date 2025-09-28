import 'dart:io' show File;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';

const String botToken = 'YOUR_BOT_TOKEN';
final List<String> chatIds = ['12345678', '23456789'];

class BroadcastPage extends StatefulWidget {
  const BroadcastPage({super.key});

  @override
  _BroadcastPageState createState() => _BroadcastPageState();
}

class _BroadcastPageState extends State<BroadcastPage> {
  final TextEditingController _messageController = TextEditingController();

  bool _isBold = false;
  bool _isItalic = false;
  bool _isUnderline = false;

  File? _selectedImageFile;
  File? _selectedVideoFile;
  Uint8List? _selectedImageWeb;
  Uint8List? _selectedVideoWeb;

  String _status = '';
  DateTime? _selectedDate;

  String _selectedFont = 'Roboto';
  final List<String> _fonts = ['Roboto', 'Open Sans', 'Lobster', 'Pacifico'];

  final ImagePicker _picker = ImagePicker();

  void _toggleBold() => setState(() => _isBold = !_isBold);

  void _toggleItalic() => setState(() => _isItalic = !_isItalic);

  void _toggleUnderline() => setState(() => _isUnderline = !_isUnderline);

  Future<void> _pickImage() async {
    setState(() => _status = '');
    if (kIsWeb) {
      try {
        FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.image);
        if (result != null && result.files.single.bytes != null) {
          setState(() {
            _selectedImageWeb = result.files.single.bytes;
            _selectedVideoWeb = null;
            _selectedImageFile = null;
            _selectedVideoFile = null;
          });
        }
      } catch (e) {
        setState(() => _status = 'Failed to pick image: $e');
      }
    } else {
      try {
        final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
        if (file != null) {
          setState(() {
            _selectedImageFile = File(file.path);
            _selectedVideoFile = null;
            _selectedImageWeb = null;
            _selectedVideoWeb = null;
          });
        }
      } on PlatformException catch (e) {
        setState(() => _status = "Image pick failed: $e");
      } catch (e) {
        setState(() => _status = "Unknown error picking image.");
      }
    }
  }

  Future<void> _pickVideo() async {
    setState(() => _status = '');
    if (kIsWeb) {
      try {
        FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.video);
        if (result != null && result.files.single.bytes != null) {
          setState(() {
            _selectedVideoWeb = result.files.single.bytes;
            _selectedImageWeb = null;
            _selectedImageFile = null;
            _selectedVideoFile = null;
          });
        }
      } catch (e) {
        setState(() => _status = 'Failed to pick video: $e');
      }
    } else {
      try {
        final XFile? file = await _picker.pickVideo(source: ImageSource.gallery);
        if (file != null) {
          setState(() {
            _selectedVideoFile = File(file.path);
            _selectedImageFile = null;
            _selectedImageWeb = null;
            _selectedVideoWeb = null;
          });
        }
      } on PlatformException catch (e) {
        setState(() => _status = "Video pick failed: $e");
      } catch (e) {
        setState(() => _status = "Unknown error picking video.");
      }
    }
  }

  TextStyle get _currentTextStyle => TextStyle(
    fontWeight: _isBold ? FontWeight.bold : FontWeight.normal,
    fontStyle: _isItalic ? FontStyle.italic : FontStyle.normal,
    decoration: _isUnderline ? TextDecoration.underline : TextDecoration.none,
    fontSize: 16,
    fontFamily: _selectedFont,
  );

  Widget _buildMediaPreview() {
    if (_selectedImageFile != null) {
      return Image.file(_selectedImageFile!, height: 150, fit: BoxFit.cover);
    }
    if (_selectedVideoFile != null) {
      return Container(
        height: 150,
        color: Colors.black12,
        child: const Center(child: Icon(Icons.videocam, size: 60)),
      );
    }
    if (_selectedImageWeb != null) {
      return Image.memory(_selectedImageWeb!, height: 150, fit: BoxFit.cover);
    }
    if (_selectedVideoWeb != null) {
      return Container(
        height: 150,
        color: Colors.black12,
        child: const Center(child: Icon(Icons.videocam, size: 60)),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildPreview() {
    final text = _messageController.text.isEmpty ? "Message preview" : _messageController.text;

    final dateWidget = _selectedDate != null
        ? Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Text(
        'Scheduled Date: ${_selectedDate!.toLocal().toString().split(' ')[0]}',
        style: const TextStyle(fontStyle: FontStyle.italic),
      ),
    )
        : const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.deepPurple.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.deepPurple.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Message Preview", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 8),
          Text(text, style: _currentTextStyle),
          const SizedBox(height: 8),
          _buildMediaPreview(),
          dateWidget,
        ],
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _showPreviewDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Message Preview"),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400, maxHeight: 400),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_messageController.text, style: _currentTextStyle),
                const SizedBox(height: 12),
                _buildMediaPreview(),
                const SizedBox(height: 12),
                if (_selectedDate != null)
                  Text('Scheduled Date: ${_selectedDate!.toLocal().toString().split(' ')[0]}',
                      style: const TextStyle(fontStyle: FontStyle.italic)),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  Future<void> sendMessageToAll() async {
    String message = _messageController.text.trim();
    if (message.isEmpty &&
        _selectedImageFile == null &&
        _selectedVideoFile == null &&
        _selectedImageWeb == null &&
        _selectedVideoWeb == null) {
      setState(() {
        _status = 'Please enter message or select media.';
      });
      return;
    }

    setState(() {
      _status = 'Sending messages...';
    });

    for (final chatId in chatIds) {
      final url = 'https://api.telegram.org/bot$botToken/sendMessage';
      try {
        final res =
        await http.post(Uri.parse(url), body: {'chat_id': chatId, 'text': message});
        if (res.statusCode != 200) {
          setState(() {
            _status = 'Failed to send message to some users.';
          });
          return;
        }
      } catch (e) {
        setState(() {
          _status = 'Error sending messages: $e';
        });
        return;
      }
    }

    setState(() {
      _status = 'Broadcast completed!';
      _messageController.clear();
      _selectedImageFile = null;
      _selectedVideoFile = null;
      _selectedImageWeb = null;
      _selectedVideoWeb = null;
      _selectedDate = null;
      _isBold = false;
      _isItalic = false;
      _isUnderline = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final canSend = _messageController.text.trim().isNotEmpty ||
        _selectedImageFile != null ||
        _selectedVideoFile != null ||
        _selectedImageWeb != null ||
        _selectedVideoWeb != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Advanced Broadcast Panel')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Font selector drop-down
            Row(
              children: [
                const Text('Font Style: '),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: _selectedFont,
                  items: _fonts.map((font) {
                    return DropdownMenuItem(
                      value: font,
                      child: Text(font, style: TextStyle(fontFamily: font)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedFont = value;
                      });
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _messageController,
              maxLines: null,
              decoration: InputDecoration(
                labelText: 'Enter message',
                border: const OutlineInputBorder(),
                suffixIcon: Wrap(
                  spacing: 8,
                  children: [
                    IconButton(
                      icon: Icon(Icons.format_bold,
                          color: _isBold ? Colors.deepPurple : null),
                      onPressed: _toggleBold,
                      tooltip: 'Bold',
                    ),
                    IconButton(
                      icon: Icon(Icons.format_italic,
                          color: _isItalic ? Colors.deepPurple : null),
                      onPressed: _toggleItalic,
                      tooltip: 'Italic',
                    ),
                    IconButton(
                      icon: Icon(Icons.format_underlined,
                          color: _isUnderline ? Colors.deepPurple : null),
                      onPressed: _toggleUnderline,
                      tooltip: 'Underline',
                    ),
                  ],
                ),
              ),
              onChanged: (value) => setState(() {}),
            ),
            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.image),
                  label: const Text('Pick Image'),
                ),
                ElevatedButton.icon(
                  onPressed: _pickVideo,
                  icon: const Icon(Icons.videocam),
                  label: const Text('Pick Video'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _selectDate(context),
                  icon: const Icon(Icons.calendar_today),
                  label: Text(_selectedDate == null
                      ? 'Pick Date'
                      : _selectedDate!.toLocal().toString().split(' ')[0]),
                ),
                if (_selectedImageFile != null ||
                    _selectedVideoFile != null ||
                    _selectedImageWeb != null ||
                    _selectedVideoWeb != null)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    tooltip: 'Clear media',
                    onPressed: () {
                      setState(() {
                        _selectedImageFile = null;
                        _selectedVideoFile = null;
                        _selectedImageWeb = null;
                        _selectedVideoWeb = null;
                      });
                    },
                  ),
              ],
            ),

            const SizedBox(height: 20),

            _buildPreview(),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: _showPreviewDialog,
              icon: const Icon(Icons.preview),
              label: const Text('Preview Message'),
              style:
              ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
            ),

            const SizedBox(height: 12),

            ElevatedButton.icon(
              onPressed: canSend ? sendMessageToAll : null,
              icon: const Icon(Icons.send),
              label: const Text('Send to All Users'),
              style:
              ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
            ),

            const SizedBox(height: 12),

            Text(
              _status,
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple),
            ),
          ],
        ),
      ),
    );
  }
}
