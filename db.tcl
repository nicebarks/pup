package require sqlite3

proc initdb {} {
    puts -nonewline "initializing database..."
    db eval {
        create table if not exists __pup_word(
            id integer primary key not null,
            name text not null,
            code blob not null
        );
        create table if not exists __pup_data(
            id integer primary key not null,
            data blob not null
        );
        create table if not exists __pup_kv(
            key text primary key,
            value any
        ) without rowid;
    }
    puts " done :o3"
}

# key/value store
proc kvPut {key value} {
    if {[db exists {select * from __pup_kv where key=$key}]} {
        db eval {delete from __pup_kv where key=$key}
    }
    if {[string is integer $value]} {
        db eval {
            insert into __pup_kv (key, value)
            values ($key, cast($value as integer))
        }
    } else {
        db eval {
            insert into __pup_kv (key, value)
            values ($key, cast($value as text))
        }
    }
}
proc kvGet {key} {
    db eval {select value from __pup_kv where key=$key}
}
