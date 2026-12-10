<?php
/**
 * @copyright Copyright (c) 2026 米柚工作室
 * @license https://opensource.org/licenses/Apache-2.0
 * @link https://www.miucms.com
 */

namespace app\admin\model;

use think\Model;
use think\facade\Db;

class ChannelField extends Model
{
    public static function navScope(array $field): ?array
    {
        $stored = $field['display_nav_ids'] ?? null;
        if ($stored === null) {
            return null;
        }
        $ids = json_decode($stored, true);
        return is_array($ids) ? $ids : [];
    }

    public static function formFields(int $channelId, int $navId, bool $canChangeNav = false): array
    {
        $fields = Db::name('channel_field')->where(['channel_id' => $channelId, 'status' => 1, 'is_system' => 0])
            ->order('sort asc,id asc')->select()->toArray();
        foreach ($fields as $key => &$field) {
            $ids = self::navScope($field);
            if ($ids === null) {
                continue;
            }
            $hidden = !in_array($navId, $ids, true);
            if ($hidden && !$canChangeNav) {
                unset($fields[$key]);
            } elseif ($canChangeNav) {
                $field['admin_nav_scope'] = json_encode($ids);
                $field['admin_nav_hidden'] = $hidden;
            }
        }
        unset($field);
        return array_values($fields);
    }

    public static function filterPostedFields(int $channelId, int $navId, string $entityType, array &$data, array &$translations): void
    {
        $fields = Db::name('channel_field')->where(['channel_id' => $channelId, 'is_system' => 0])->select();
        foreach ($fields as $field) {
            $ids = self::navScope($field);
            if ($ids === null || in_array($navId, $ids, true)) {
                continue;
            }
            $name = $field['name'];
            unset($data[$name]);
            foreach ($translations as &$language) {
                if (is_array($language[$entityType] ?? null)) {
                    unset($language[$entityType][$name]);
                }
            }
            unset($language);
        }
    }

    public static function ensureNavScopeColumn(): void
    {
        $table = Db::name('channel_field')->getTable();
        $db = Db::connect();
        if (in_array('display_nav_ids', $db->getTableFields($table), true)) {
            return;
        }
        if (!preg_match('/\A[A-Za-z0-9_]+\z/', $table)) {
            throw new \RuntimeException('模型字段表名称无效');
        }
        try {
            $db->execute("ALTER TABLE `{$table}` ADD COLUMN `display_nav_ids` TEXT NULL COMMENT '后台显示栏目ID（NULL为全部栏目）'");
        } catch (\Throwable $exception) {
            if (!in_array('display_nav_ids', $db->getSchemaInfo($table, true)['fields'], true)) {
                throw $exception;
            }
            return;
        }
        $db->getSchemaInfo($table, true);
    }

    public static function removeDeletedNavs(array $ids): void
    {
        $query = Db::name('channel_field');
        if (!$ids || !in_array('display_nav_ids', Db::connect()->getTableFields($query->getTable()), true)) {
            return;
        }
        $fields = $query->whereNotNull('display_nav_ids')->where('is_system', 0)
            ->field('id,display_nav_ids')->lock(true)->select();
        foreach ($fields as $field) {
            $scope = self::navScope($field);
            $remaining = array_values(array_diff($scope, $ids));
            if ($scope !== $remaining) {
                Db::name('channel_field')->where('id', $field['id'])->update(['display_nav_ids' => json_encode($remaining)]);
            }
        }
    }
}
