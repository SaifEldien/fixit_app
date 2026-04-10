import 'package:fixit_app/core/config/app_config.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

GraphQLClient? buildFixitGraphqlClient() {
  final url = AppConfig.graphqlUrl.trim();
  if (url.isEmpty) return null;
  final link = HttpLink(url);
  return GraphQLClient(cache: GraphQLCache(), link: link);
}

