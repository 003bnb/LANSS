# TP8B.1 — Extrait de configuration FreeRADIUS (SRV-LDAP)

Source : `/etc/freeradius/3.0/` sur SRV-LDAP (10.10.100.12).
Extrait relevé le 2026-12-19.

## 1. clients.conf — client local (radtest)

```text
client localhost {
	ipaddr = 127.0.0.1
	proto = *
	secret = testing123
	nas_type	 = other
	limit {
		max_connections = 16
		lifetime = 0
		idle_timeout = 30
	}
}

client localhost_ipv6 {
	ipv6addr	= ::1
	secret		= testing123
}
```

## 2. mods-enabled/ldap — interrogation de l'annuaire OpenLDAP

```text
ldap {
	server = "127.0.0.1"
	identity = "uid=svc-radius,ou=agents,dc=example,dc=com"
	password = "svcsecret"
	base_dn = "ou=agents,dc=example,dc=com"

	update {
		control:Password-With-Header	+= 'userPassword'
		control:			+= 'radiusControlAttribute'
		request:			+= 'radiusRequestAttribute'
		reply:				+= 'radiusReplyAttribute'
	}

	user {
		base_dn = "ou=agents,dc=example,dc=com"
		filter = "(uid=%{%{Stripped-User-Name}:-%{User-Name}})"
	}
}
```

## 3. sites-enabled/default — modules d'autorisation et d'authentification

```text
authorize {
	...
	-ldap
	...
	pap
}

authenticate {
	Auth-Type PAP {
		pap
	}

	Auth-Type CHAP {
		chap
	}
}
```

## 4. users — comptes de test locaux

```text
alice Cleartext-Password := "secret"
```

## 5. Test radtest

```text
radtest alice secret 127.0.0.1 0 testing123
```

Réponse attendue : `Access-Accept`.
