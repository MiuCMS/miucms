<?php
namespace app\exception;

use think\exception\Handle;
use think\exception\HttpException;
use think\exception\ValidateException;
use think\Response;
use Throwable;
use WeakMap;

class Http extends Handle
{
    /** @var WeakMap<Throwable, string>|null */
    private static ?WeakMap $errorIds = null;

    public function report(Throwable $exception): void
    {
        if (!$this->shouldNumber($exception)) {
            parent::report($exception);
            return;
        }

        $log = sprintf('[%s][%s] %s [%s:%d]',
            $this->errorId($exception),
            $this->getCode($exception),
            $exception->getMessage(),
            $exception->getFile(),
            $exception->getLine()
        );
        if ($this->app->config->get('log.record_trace')) {
            $log .= PHP_EOL . $exception->getTraceAsString();
        }
        try {
            $this->app->log->record($log, 'error');
        } catch (Throwable) {
            // 日志写入异常时仍需返回错误页。
        }
    }

	public function render($request, Throwable $e): Response
    {
        if ($this->shouldNumber($e)) {
            if ($request->isAjax()) {
                $status = $e instanceof HttpException ? $e->getStatusCode() : 500;
                $response = Response::create($this->getDeployMsg($e), 'json', $status);
                if ($e instanceof HttpException) {
                    $response->header($e->getHeaders());
                }
            } else {
                $response = $this->convertExceptionToResponse($request, $e);
            }
            return $response->header(['Cache-Control' => 'no-store']);
        }

        // 参数验证错误
        if ($e instanceof ValidateException) {
            //return json($e->getError(), 422);
			to_assign(1, $e->getError(), [], '', 422);
        }

        // 请求异常
        if ($e instanceof HttpException && $request->isAjax()) {
            //return response($e->getMessage(), $e->getStatusCode());
			to_assign(1, $e->getMessage(), [], '', $e->getStatusCode());
        }

        // 其他错误交给系统处理
        return parent::render($request, $e);
    }

    protected function getDeployMsg(Throwable $exception): array
    {
        if (!$this->shouldNumber($exception)) {
            return parent::getDeployMsg($exception);
        }

        $errorId = $this->errorId($exception);
        return [
            'code' => $this->getCode($exception),
            'message' => '😔页面暂时无法打开，请稍后重试。错误编号： ' . $errorId,
            'error_id' => $errorId,
        ];
    }

    private function shouldNumber(Throwable $exception): bool
    {
        if ($this->app->isDebug() || $this->app->runningInConsole()) {
            return false;
        }
        if ($exception instanceof HttpException) {
            return $exception->getStatusCode() >= 500;
        }
        return !$this->isIgnoreReport($exception);
    }

    private function errorId(Throwable $exception): string
    {
        self::$errorIds ??= new WeakMap();
        return self::$errorIds[$exception] ??= 'MIU-' . date('Ymd') . '-' . strtoupper(bin2hex(random_bytes(6)));
    }
}
