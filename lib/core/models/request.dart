abstract class Request<T> {
  Map<String, dynamic> toJSON(T object);
}
