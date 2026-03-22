// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'streak_log.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetStreakLogCollection on Isar {
  IsarCollection<StreakLog> get streakLogs => this.collection();
}

const StreakLogSchema = CollectionSchema(
  name: r'StreakLog',
  id: 1072958436228207540,
  properties: {
    r'achievedAt': PropertySchema(
      id: 0,
      name: r'achievedAt',
      type: IsarType.dateTime,
    ),
    r'milestoneDays': PropertySchema(
      id: 1,
      name: r'milestoneDays',
      type: IsarType.long,
    ),
    r'taskId': PropertySchema(
      id: 2,
      name: r'taskId',
      type: IsarType.long,
    )
  },
  estimateSize: _streakLogEstimateSize,
  serialize: _streakLogSerialize,
  deserialize: _streakLogDeserialize,
  deserializeProp: _streakLogDeserializeProp,
  idName: r'id',
  indexes: {
    r'taskId': IndexSchema(
      id: -6391211041487498726,
      name: r'taskId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'taskId',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _streakLogGetId,
  getLinks: _streakLogGetLinks,
  attach: _streakLogAttach,
  version: '3.1.0+1',
);

int _streakLogEstimateSize(
  StreakLog object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _streakLogSerialize(
  StreakLog object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.achievedAt);
  writer.writeLong(offsets[1], object.milestoneDays);
  writer.writeLong(offsets[2], object.taskId);
}

StreakLog _streakLogDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = StreakLog();
  object.achievedAt = reader.readDateTime(offsets[0]);
  object.id = id;
  object.milestoneDays = reader.readLong(offsets[1]);
  object.taskId = reader.readLong(offsets[2]);
  return object;
}

P _streakLogDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readLong(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _streakLogGetId(StreakLog object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _streakLogGetLinks(StreakLog object) {
  return [];
}

void _streakLogAttach(IsarCollection<dynamic> col, Id id, StreakLog object) {
  object.id = id;
}

extension StreakLogQueryWhereSort
    on QueryBuilder<StreakLog, StreakLog, QWhere> {
  QueryBuilder<StreakLog, StreakLog, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterWhere> anyTaskId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'taskId'),
      );
    });
  }
}

extension StreakLogQueryWhere
    on QueryBuilder<StreakLog, StreakLog, QWhereClause> {
  QueryBuilder<StreakLog, StreakLog, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterWhereClause> idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterWhereClause> taskIdEqualTo(
      int taskId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'taskId',
        value: [taskId],
      ));
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterWhereClause> taskIdNotEqualTo(
      int taskId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'taskId',
              lower: [],
              upper: [taskId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'taskId',
              lower: [taskId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'taskId',
              lower: [taskId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'taskId',
              lower: [],
              upper: [taskId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterWhereClause> taskIdGreaterThan(
    int taskId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'taskId',
        lower: [taskId],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterWhereClause> taskIdLessThan(
    int taskId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'taskId',
        lower: [],
        upper: [taskId],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterWhereClause> taskIdBetween(
    int lowerTaskId,
    int upperTaskId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'taskId',
        lower: [lowerTaskId],
        includeLower: includeLower,
        upper: [upperTaskId],
        includeUpper: includeUpper,
      ));
    });
  }
}

extension StreakLogQueryFilter
    on QueryBuilder<StreakLog, StreakLog, QFilterCondition> {
  QueryBuilder<StreakLog, StreakLog, QAfterFilterCondition> achievedAtEqualTo(
      DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'achievedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterFilterCondition>
      achievedAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'achievedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterFilterCondition> achievedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'achievedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterFilterCondition> achievedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'achievedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterFilterCondition>
      milestoneDaysEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'milestoneDays',
        value: value,
      ));
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterFilterCondition>
      milestoneDaysGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'milestoneDays',
        value: value,
      ));
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterFilterCondition>
      milestoneDaysLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'milestoneDays',
        value: value,
      ));
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterFilterCondition>
      milestoneDaysBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'milestoneDays',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterFilterCondition> taskIdEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'taskId',
        value: value,
      ));
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterFilterCondition> taskIdGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'taskId',
        value: value,
      ));
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterFilterCondition> taskIdLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'taskId',
        value: value,
      ));
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterFilterCondition> taskIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'taskId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension StreakLogQueryObject
    on QueryBuilder<StreakLog, StreakLog, QFilterCondition> {}

extension StreakLogQueryLinks
    on QueryBuilder<StreakLog, StreakLog, QFilterCondition> {}

extension StreakLogQuerySortBy on QueryBuilder<StreakLog, StreakLog, QSortBy> {
  QueryBuilder<StreakLog, StreakLog, QAfterSortBy> sortByAchievedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'achievedAt', Sort.asc);
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterSortBy> sortByAchievedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'achievedAt', Sort.desc);
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterSortBy> sortByMilestoneDays() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'milestoneDays', Sort.asc);
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterSortBy> sortByMilestoneDaysDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'milestoneDays', Sort.desc);
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterSortBy> sortByTaskId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'taskId', Sort.asc);
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterSortBy> sortByTaskIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'taskId', Sort.desc);
    });
  }
}

extension StreakLogQuerySortThenBy
    on QueryBuilder<StreakLog, StreakLog, QSortThenBy> {
  QueryBuilder<StreakLog, StreakLog, QAfterSortBy> thenByAchievedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'achievedAt', Sort.asc);
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterSortBy> thenByAchievedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'achievedAt', Sort.desc);
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterSortBy> thenByMilestoneDays() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'milestoneDays', Sort.asc);
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterSortBy> thenByMilestoneDaysDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'milestoneDays', Sort.desc);
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterSortBy> thenByTaskId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'taskId', Sort.asc);
    });
  }

  QueryBuilder<StreakLog, StreakLog, QAfterSortBy> thenByTaskIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'taskId', Sort.desc);
    });
  }
}

extension StreakLogQueryWhereDistinct
    on QueryBuilder<StreakLog, StreakLog, QDistinct> {
  QueryBuilder<StreakLog, StreakLog, QDistinct> distinctByAchievedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'achievedAt');
    });
  }

  QueryBuilder<StreakLog, StreakLog, QDistinct> distinctByMilestoneDays() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'milestoneDays');
    });
  }

  QueryBuilder<StreakLog, StreakLog, QDistinct> distinctByTaskId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'taskId');
    });
  }
}

extension StreakLogQueryProperty
    on QueryBuilder<StreakLog, StreakLog, QQueryProperty> {
  QueryBuilder<StreakLog, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<StreakLog, DateTime, QQueryOperations> achievedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'achievedAt');
    });
  }

  QueryBuilder<StreakLog, int, QQueryOperations> milestoneDaysProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'milestoneDays');
    });
  }

  QueryBuilder<StreakLog, int, QQueryOperations> taskIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'taskId');
    });
  }
}
