<?php

 class Periodo{

    public function buscarPeriodo($periodo){

        return DataBase::table('Tb_Periodo')->select()->where("Per_nome = :periodo", ["periodo" => $periodo]);

    }

    public function inserirInstrutorPeriodo($idInstrutor, $idPeriodo){

        $arr = [
            "Inp_instrutorid" => $idInstrutor,
            "Inp_periodoid" => $idPeriodo
        ];

        return DataBase::table('Tb_InstrutorPeriodo')->insert($arr);

    }

    public function removerPeriodosInstrutor($idInstrutor){

        return DataBase::table('Tb_InstrutorPeriodo')->delete()->where("Inp_instrutorid = :idInstrutor",["idInstrutor" => $idInstrutor]);
        
    }

}

?>


