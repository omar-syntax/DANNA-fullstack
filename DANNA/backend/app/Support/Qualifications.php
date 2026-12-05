<?php

namespace App\Support;

/**
 * Normalises doctor qualifications into a predictable, localised shape.
 *
 * Doctor qualifications are edited as free text by hospital staff, but some
 * records were imported as a JSON array of `{ "en": "...", "ar": "..." }`
 * objects. Both representations (and a few mixed variants) must reach the
 * mobile clients as a clean list of bilingual entries.
 */
class Qualifications
{
    /**
     * @return list<array{en: string, ar: string}>
     */
    public static function parse(?string $value): array
    {
        $value = trim((string) $value);

        if ($value === '') {
            return [];
        }

        $decoded = self::decode($value);

        if (is_array($decoded)) {
            return self::normaliseList($decoded);
        }

        return self::splitPlainText($value);
    }

    private static function decode(string $value): mixed
    {
        $trimmed = trim($value);

        if ($trimmed === '' || ! in_array($trimmed[0], ['[', '{'], true)) {
            return null;
        }

        $decoded = json_decode($trimmed, true);

        return json_last_error() === JSON_ERROR_NONE ? $decoded : null;
    }

    /**
     * @param  array<mixed>  $items
     * @return list<array{en: string, ar: string}>
     */
    private static function normaliseList(array $items): array
    {
        $result = [];

        foreach ($items as $item) {
            foreach (self::normaliseItem($item) as $entry) {
                $result[] = $entry;
            }
        }

        return $result;
    }

    /**
     * @return list<array{en: string, ar: string}>
     */
    private static function normaliseItem(mixed $item): array
    {
        if (is_array($item)) {
            $en = is_string($item['en'] ?? null) ? trim($item['en']) : '';
            $ar = is_string($item['ar'] ?? null) ? trim($item['ar']) : '';

            if ($en !== '' || $ar !== '') {
                return [[
                    'en' => $en !== '' ? $en : $ar,
                    'ar' => $ar !== '' ? $ar : $en,
                ]];
            }

            // An array without localised keys (for example a nested list).
            return self::normaliseList($item);
        }

        if (is_string($item)) {
            $trimmed = trim($item);

            if ($trimmed === '') {
                return [];
            }

            $decoded = self::decode($trimmed);

            if (is_array($decoded)) {
                return self::normaliseList($decoded);
            }

            return self::splitPlainText($trimmed);
        }

        return [];
    }

    /**
     * @return list<array{en: string, ar: string}>
     */
    private static function splitPlainText(string $value): array
    {
        $parts = preg_split('/\r\n|\r|\n|;|•/u', $value) ?: [];
        $result = [];

        foreach ($parts as $part) {
            $part = trim((string) $part);

            if ($part !== '') {
                $result[] = ['en' => $part, 'ar' => $part];
            }
        }

        return $result;
    }
}
