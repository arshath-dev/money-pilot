import 'dart:async';
import 'dart:io';

class AiErrorMapper {
  static String toUserMessage({
    required int? statusCode,
    required String? responseBody,
    Object? exception,
  }) {
    if (exception != null) {
      if (exception is SocketException) {
        return 'MoneyPilot could not reach Gemini. Check your connection and try again.';
      } else if (exception is TimeoutException) {
        return 'Gemini request timed out. Please try again.';
      } else if (exception is FormatException) {
        return 'Gemini returned an unexpected response format.';
      }
    }

    if (statusCode != null) {
      switch (statusCode) {
        case 400:
          return 'Gemini rejected the request. Check model and request size.';
        case 401:
          return 'Your Gemini API key was rejected. Open AI Settings and check the key.';
        case 403:
          return 'Your API key is not authorized for Gemini.';
        case 404:
          return 'The selected Gemini model is not available. Refresh models in AI Settings.';
        case 429:
          return 'Gemini quota limit reached. Please try again later.';
        case 500:
        case 502:
        case 503:
          return 'Gemini service error. Try again later.';
        default:
          if (statusCode >= 400 && statusCode < 500) {
            return 'Gemini API error ($statusCode). Please check your settings.';
          } else if (statusCode >= 500) {
            return 'Gemini server is currently unavailable ($statusCode).';
          }
      }
    }

    if (exception != null) {
      final eStr = exception.toString();
      if (eStr.contains('API key is empty') || eStr.contains('API key is missing')) {
        return 'AI API key missing. Add your Gemini API key in AI Settings before using Ask MoneyPilot.';
      }
    }

    return 'An unexpected error occurred. Please try again.';
  }
}
