import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

/// Represents an uploaded file returned by the backend.
class UploadedFile {
  final String id;
  final String fileName;
  final String fileUrl;
  final String mimeType;
  final int fileSize;

  const UploadedFile({
    required this.id,
    required this.fileName,
    required this.fileUrl,
    required this.mimeType,
    required this.fileSize,
  });

  factory UploadedFile.fromJson(Map<String, dynamic> json) {
    return UploadedFile(
      id: json['id']?.toString() ?? '',
      fileName: json['fileName']?.toString() ?? '',
      fileUrl: json['fileUrl']?.toString() ?? '',
      mimeType: json['mimeType']?.toString() ?? '',
      fileSize: (json['fileSize'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Reusable file upload service for AgroLink.
///
/// Responsibilities:
/// - Select one or multiple documents.
/// - Select images from gallery.
/// - Capture images using camera.
/// - Validate file size and extension.
/// - Upload files using Dio multipart requests.
/// - Attach JWT authentication.
/// - Track upload progress.
class FileUploadService {
  final Dio _dio;
  final ImagePicker _imagePicker;

  FileUploadService({
    required String baseUrl,
    required String Function() getAccessToken,
    Dio? dio,
    ImagePicker? imagePicker,
  }) : _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: baseUrl,
               connectTimeout: const Duration(seconds: 30),
               receiveTimeout: const Duration(seconds: 60),
               sendTimeout: const Duration(seconds: 120),
               headers: {'Accept': 'application/json'},
             ),
           ),
       _imagePicker = imagePicker ?? ImagePicker() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = getAccessToken();

          if (token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          handler.next(options);
        },
      ),
    );
  }

  /// Maximum allowed file size: 20 MB.
  static const int maxFileSize = 20 * 1024 * 1024;

  /// File extensions supported by AgroLink.
  static const List<String> allowedExtensions = [
    'jpg',
    'jpeg',
    'png',
    'webp',
    'pdf',
    'doc',
    'docx',
    'xls',
    'xlsx',
    'mp4',
  ];

  // --------------------------------------------------
  // 1. DOCUMENT PICKING
  // --------------------------------------------------

  /// Select one or multiple documents.
  ///
  /// file_picker 13.x:
  /// - pickFile() returns one PlatformFile?.
  /// - pickFiles() returns List<PlatformFile>.
  Future<List<PlatformFile>> pickDocuments({bool allowMultiple = false}) async {
    try {
      final List<PlatformFile> files;

      if (allowMultiple) {
        files = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: allowedExtensions,
        );
      } else {
        final file = await FilePicker.pickFile(
          type: FileType.custom,
          allowedExtensions: allowedExtensions,
        );

        files = file == null ? [] : [file];
      }

      if (files.isEmpty) {
        return [];
      }

      for (final file in files) {
        final size = file.lengthSync() ?? await file.length();

        if (size == null) {
          throw FileUploadException(
            'Unable to determine the size of ${file.name}.',
          );
        }

        _validateSize(size);
        _validateExtension(file.name);
      }

      return files;
    } on FileUploadException {
      rethrow;
    } catch (error) {
      throw FileUploadException('Unable to select documents: $error');
    }
  }

  // --------------------------------------------------
  // 2. IMAGE PICKING
  // --------------------------------------------------

  /// Select an image from the gallery.
  Future<XFile?> pickImageFromGallery() async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image == null) {
        return null;
      }

      final bytes = await image.readAsBytes();

      _validateSize(bytes.length);
      _validateExtension(image.name);

      return image;
    } on FileUploadException {
      rethrow;
    } catch (error) {
      throw FileUploadException('Unable to select image: $error');
    }
  }

  /// Capture an image using the camera.
  Future<XFile?> captureImage() async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (image == null) {
        return null;
      }

      final bytes = await image.readAsBytes();

      _validateSize(bytes.length);
      _validateExtension(image.name);

      return image;
    } on FileUploadException {
      rethrow;
    } catch (error) {
      throw FileUploadException('Unable to capture image: $error');
    }
  }

  // --------------------------------------------------
  // 3. DOCUMENT UPLOAD
  // --------------------------------------------------

  /// Upload a selected document.
  ///
  /// Uses readAsBytes() instead of file.path.
  /// This supports platforms where a local path is unavailable.
  Future<UploadedFile> uploadDocument({
    required PlatformFile file,
    required String endpoint,
    String fieldName = 'file',
    Map<String, dynamic>? additionalData,
    ProgressCallback? onProgress,
  }) async {
    try {
      _validateExtension(file.name);

      final bytes = await file.readAsBytes();

      _validateSize(bytes.length);

      return _uploadBytes(
        bytes: bytes,
        fileName: file.name,
        endpoint: endpoint,
        fieldName: fieldName,
        additionalData: additionalData,
        onProgress: onProgress,
      );
    } on FileUploadException {
      rethrow;
    } catch (error) {
      throw FileUploadException('Unable to upload document: $error');
    }
  }

  // --------------------------------------------------
  // 4. IMAGE UPLOAD
  // --------------------------------------------------

  /// Upload an image selected from gallery or camera.
  Future<UploadedFile> uploadImage({
    required XFile image,
    required String endpoint,
    String fieldName = 'file',
    Map<String, dynamic>? additionalData,
    ProgressCallback? onProgress,
  }) async {
    try {
      _validateExtension(image.name);

      final bytes = await image.readAsBytes();

      _validateSize(bytes.length);

      return _uploadBytes(
        bytes: bytes,
        fileName: image.name,
        endpoint: endpoint,
        fieldName: fieldName,
        additionalData: additionalData,
        onProgress: onProgress,
      );
    } on FileUploadException {
      rethrow;
    } catch (error) {
      throw FileUploadException('Unable to upload image: $error');
    }
  }

  // --------------------------------------------------
  // 5. GENERIC FILE UPLOAD
  // --------------------------------------------------

  /// Upload a file from a local filesystem path.
  ///
  /// Useful for files already available through dart:io.
  Future<UploadedFile> uploadFile({
    required File file,
    required String fileName,
    required String endpoint,
    String fieldName = 'file',
    Map<String, dynamic>? additionalData,
    ProgressCallback? onProgress,
  }) async {
    try {
      _validateExtension(fileName);

      if (!await file.exists()) {
        throw const FileUploadException('Selected file does not exist.');
      }

      final bytes = await file.readAsBytes();

      _validateSize(bytes.length);

      return _uploadBytes(
        bytes: bytes,
        fileName: fileName,
        endpoint: endpoint,
        fieldName: fieldName,
        additionalData: additionalData,
        onProgress: onProgress,
      );
    } on FileUploadException {
      rethrow;
    } catch (error) {
      throw FileUploadException('Unable to upload file: $error');
    }
  }

  // --------------------------------------------------
  // 6. INTERNAL MULTIPART UPLOAD
  // --------------------------------------------------

  /// Shared upload implementation.
  Future<UploadedFile> _uploadBytes({
    required List<int> bytes,
    required String fileName,
    required String endpoint,
    required String fieldName,
    Map<String, dynamic>? additionalData,
    ProgressCallback? onProgress,
  }) async {
    if (endpoint.trim().isEmpty) {
      throw const FileUploadException('Upload endpoint is required.');
    }

    if (fieldName.trim().isEmpty) {
      throw const FileUploadException('Upload field name is required.');
    }

    if (bytes.isEmpty) {
      throw const FileUploadException('Cannot upload an empty file.');
    }

    _validateSize(bytes.length);
    _validateExtension(fileName);

    try {
      final multipartFile = MultipartFile.fromBytes(bytes, filename: fileName);

      final formData = FormData.fromMap({
        ...?additionalData,
        fieldName: multipartFile,
      });

      final response = await _dio.post(
        endpoint,
        data: formData,
        onSendProgress: onProgress,
      );

      final data = response.data;

      if (data is! Map) {
        throw const FileUploadException('Invalid server response.');
      }

      final fileData = data['file'];

      if (fileData is! Map) {
        throw const FileUploadException(
          'Uploaded file information is missing.',
        );
      }

      return UploadedFile.fromJson(Map<String, dynamic>.from(fileData));
    } on DioException catch (error) {
      final responseData = error.response?.data;

      final serverMessage = responseData is Map
          ? responseData['message']?.toString()
          : null;

      throw FileUploadException(
        serverMessage ?? error.message ?? 'File upload failed.',
      );
    } on FileUploadException {
      rethrow;
    } catch (error) {
      throw FileUploadException('File upload failed: $error');
    }
  }

  // --------------------------------------------------
  // 7. VALIDATION
  // --------------------------------------------------

  /// Validate file size.
  void _validateSize(int size) {
    if (size > maxFileSize) {
      throw const FileUploadException('File size must not exceed 20 MB.');
    }

    if (size <= 0) {
      throw const FileUploadException('File is empty.');
    }
  }

  /// Validate file extension.
  void _validateExtension(String fileName) {
    final parts = fileName.split('.');

    if (parts.length < 2 || parts.last.isEmpty) {
      throw const FileUploadException('File has no valid extension.');
    }

    final extension = parts.last.toLowerCase();

    if (!allowedExtensions.contains(extension)) {
      throw FileUploadException('File type .$extension is not supported.');
    }
  }

  // --------------------------------------------------
  // 8. CLEANUP
  // --------------------------------------------------

  /// Close the HTTP client when the service is no longer needed.
  void dispose() {
    _dio.close();
  }
}

/// Custom exception for file operations.
class FileUploadException implements Exception {
  final String message;

  const FileUploadException(this.message);

  @override
  String toString() => message;
}
