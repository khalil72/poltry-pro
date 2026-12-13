<?php
namespace App\Core;

/**
 * Rules: required, email, url, phone, max:n, numeric, int, min:n, gt:n, date, month, in:a,b,
 * unique:table,column[,ignoreId]
 */
class Validator
{
    /** Throws ValidationException, or returns the input limited to the listed fields. */
    public static function check(array $input, array $rules, array $labels = []): array
    {
        $errors = [];
        $clean = [];
        foreach ($rules as $field => $ruleset) {
            $rs = is_array($ruleset) ? $ruleset : array_filter(explode('|', $ruleset));
            $v = $input[$field] ?? null;
            $v = is_string($v) ? trim($v) : $v;
            if (is_array($v)) {
                $errors[$field] = __('Invalid value.');
                continue;
            }
            $label = __($labels[$field] ?? ucfirst(str_replace('_', ' ', preg_replace('/_id$/', '', $field))));
            $empty = $v === null || $v === '';
            foreach ($rs as $rule) {
                [$name, $arg] = array_pad(explode(':', $rule, 2), 2, null);
                if ($name === 'required') {
                    if ($empty) {
                        $errors[$field] = __(':label is required.', ['label' => $label]);
                        break;
                    }
                    continue;
                }
                if ($empty) {
                    continue;
                }
                $err = self::rule($name, $arg, $v, $label);
                if ($err) {
                    $errors[$field] = $err;
                    break;
                }
            }
            $clean[$field] = $empty ? null : $v;
        }
        if ($errors) {
            throw new ValidationException($errors);
        }
        return $clean;
    }

    private static function rule(string $name, ?string $arg, mixed $v, string $label): ?string
    {
        switch ($name) {
            case 'email':
                return filter_var($v, FILTER_VALIDATE_EMAIL) ? null : __(':label must be a valid email address.', ['label' => $label]);
            case 'url':
                return filter_var($v, FILTER_VALIDATE_URL) && preg_match('#^https?://#i', $v) ? null : __(':label must be a full web address starting with http:// or https://.', ['label' => $label]);
            case 'phone':
                return preg_match('/^[0-9+() .\-]{5,40}$/', $v) ? null : __(':label must be a valid phone number.', ['label' => $label]);
            case 'max':
                return mb_strlen((string) $v) <= (int) $arg ? null : __(':label must be :n characters or fewer.', ['label' => $label, 'n' => $arg]);
            case 'numeric':
                return is_numeric($v) ? null : __(':label must be a number.', ['label' => $label]);
            case 'int':
                return filter_var($v, FILTER_VALIDATE_INT) !== false ? null : __(':label must be a whole number.', ['label' => $label]);
            case 'min':
                return is_numeric($v) && $v >= (float) $arg ? null : __(':label must be at least :n.', ['label' => $label, 'n' => $arg]);
            case 'gt':
                return is_numeric($v) && $v > (float) $arg ? null : __(':label must be greater than :n.', ['label' => $label, 'n' => $arg]);
            case 'date':
                $d = \DateTime::createFromFormat('Y-m-d', (string) $v);
                return $d && $d->format('Y-m-d') === $v ? null : __(':label must be a valid date.', ['label' => $label]);
            case 'month':
                return preg_match('/^\d{4}-(0[1-9]|1[0-2])$/', $v) ? null : __(':label must be a month like 2026-05.', ['label' => $label]);
            case 'in':
                return in_array((string) $v, explode(',', (string) $arg), true) ? null : __(':label has an invalid value.', ['label' => $label]);
            case 'unique':
                [$table, $col, $ignore, $scope] = array_pad(explode(',', (string) $arg), 4, null);
                $sql = "SELECT COUNT(*) FROM `$table` WHERE `$col`=?";
                $p = [$v];
                if ($ignore) {
                    $sql .= ' AND id<>?';
                    $p[] = $ignore;
                }
                if ($scope === 'org') {
                    $sql .= ' AND organisation_id=?';
                    $p[] = Tenant::id();
                }
                return Database::value($sql, $p) ? __('This :label is already in use.', ['label' => $label]) : null;
        }
        throw new \LogicException("Unknown validation rule: $name");
    }
}
