<?php
declare(strict_types=1);

const YT_CHANNEL_ID = 'UC4c27LlQRvlwNF0PakNlOyw';

function youtube_videos(): array
{
    $cache = dirname(__DIR__) . '/storage/cache/youtube.json';
    if (is_file($cache) && filemtime($cache) > time() - 900) {
        $json = json_decode((string) file_get_contents($cache), true);
        if (is_array($json)) {
            return $json;
        }
    }
    $url = 'https://www.youtube.com/feeds/videos.xml?channel_id=' . YT_CHANNEL_ID;
    $ctx = stream_context_create([
        'http' => [
            'timeout' => 8,
            'header' => "User-Agent: ValorMusical/1.0\r\n",
        ],
    ]);
    $xml = @file_get_contents($url, false, $ctx);
    $videos = [];
    if ($xml) {
        if (preg_match_all('#<entry>(.*?)</entry>#s', $xml, $entries)) {
            foreach ($entries[1] as $entry) {
                preg_match('#<yt:videoId>([^<]+)</yt:videoId>#', $entry, $id);
                preg_match('#<title>([^<]+)</title>#', $entry, $title);
                preg_match('#<published>([^<]+)</published>#', $entry, $pub);
                preg_match('#<media:description>([^<]*)</media:description>#', $entry, $desc);
                if (empty($id[1])) {
                    continue;
                }
                $t = html_entity_decode($title[1] ?? '', ENT_QUOTES, 'UTF-8');
                $kind = preg_match('/clipe|clip|#shorts/i', $t) ? 'clip' : 'episode';
                $videos[] = [
                    'id' => $id[1],
                    'title' => $t,
                    'description' => html_entity_decode($desc[1] ?? '', ENT_QUOTES, 'UTF-8'),
                    'published' => $pub[1] ?? '',
                    'thumbnail' => 'https://i.ytimg.com/vi/' . $id[1] . '/hqdefault.jpg',
                    'kind' => $kind,
                ];
            }
        }
    }
    @mkdir(dirname($cache), 0775, true);
    @file_put_contents($cache, json_encode($videos, JSON_UNESCAPED_UNICODE));
    return $videos;
}
