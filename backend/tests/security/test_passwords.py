from app.security.passwords import PasswordHasher


def test_password_hash_is_salted_and_verifiable() -> None:
    hasher = PasswordHasher(rounds=4)

    first = hasher.hash("correct horse battery staple")
    second = hasher.hash("correct horse battery staple")

    assert first != second
    assert hasher.verify("correct horse battery staple", first)
    assert not hasher.verify("wrong", first)
    assert not hasher.verify("password", "not-a-valid-hash")


def test_password_hasher_identifies_weaker_cost() -> None:
    weak = PasswordHasher(rounds=4).hash("password")

    assert PasswordHasher(rounds=5).needs_rehash(weak)
    assert not PasswordHasher(rounds=4).needs_rehash(weak)
    assert PasswordHasher().needs_rehash("invalid")
