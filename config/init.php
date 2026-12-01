<?php

require_once __DIR__ . '/../vendor/autoload.php';

$dotenv = Dotenv\Dotenv::createImmutable(__DIR__ . '/..');
$dotenv->load();

define ("db_host", "localhost");
define ("db_user", "root");
define ("db_password", "");
define ("db_name", $_ENV["DB_NAME"] ?? "MatchMarcha");

/* 

__DIR__ é o diretório atual do arquivo init.php (login_test2/config)
../app/core/ 
.. sobe uma pasta, logo: sai de config 
/app/core/ : entra em app/core
resultado final: login_test2/app/core/

e assim por diante, formando:
login_test2/app/controllers/
login_test2/app/model/

*/

spl_autoload_register(function ($classname) {

    if (strcasecmp($classname, 'DataBase') === 0) {
        require_once __DIR__ . '/../app/core/Database.php';
        return;
    }

    $paths = [
        __DIR__ . '/../app/core/',
        __DIR__ . '/../app/controllers/',
        __DIR__ . '/../app/models/',
    ];

    //percorre todos os paths
    //ent ex: class UserController.php
    //vai tentar: 
    //app/core/UserController.php, n vai achar, n retorna nd
    //app/controllers/UserController.php, vai achar, e vai fazer include app/controllers/UserController.php;

    foreach ($paths as $path) {
        $file = $path . $classname . '.php';

        if (file_exists($file)) {
            include $file;
            return;
        }
    }

});

//$session = new Session();
//$session -> checkRememberMe();

?>