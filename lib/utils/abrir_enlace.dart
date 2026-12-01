// Abre un enlace externo en una pestana nueva. Solo hace algo en la web, que
// es donde se usa el backoffice; en las demas plataformas devuelve false.
export 'abrir_enlace_stub.dart'
    if (dart.library.js_interop) 'abrir_enlace_web.dart';
